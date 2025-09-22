-- Tạo tính năng đếm ngược thời gian và danh sách yêu thích cho phim SẮP_CHIẾU
-- Nâng cao trải nghiệm người dùng

-- 1. Tạo bảng danh sách yêu thích (wishlist)
CREATE TABLE IF NOT EXISTS danh_sach_yeu_thich (
    id_wishlist SERIAL PRIMARY KEY,
    id_nguoi_dung INTEGER NOT NULL,
    id_phim INTEGER NOT NULL,
    ngay_them TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    trang_thai VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (id_nguoi_dung) REFERENCES nguoi_dung(id_nguoi_dung) ON DELETE CASCADE,
    FOREIGN KEY (id_phim) REFERENCES phim(id_phim) ON DELETE CASCADE,
    UNIQUE(id_nguoi_dung, id_phim)
);

-- 2. Tạo index để tối ưu hiệu suất
CREATE INDEX IF NOT EXISTS idx_wishlist_user ON danh_sach_yeu_thich(id_nguoi_dung);
CREATE INDEX IF NOT EXISTS idx_wishlist_movie ON danh_sach_yeu_thich(id_phim);
CREATE INDEX IF NOT EXISTS idx_wishlist_status ON danh_sach_yeu_thich(trang_thai);

-- 3. Function tính thời gian đếm ngược đến ngày phát hành
CREATE OR REPLACE FUNCTION get_countdown_to_release(p_id_phim INTEGER)
RETURNS TABLE(
    id_phim INTEGER,
    ten_phim VARCHAR(255),
    ngay_phat_hanh DATE,
    thoi_gian_con_lai INTERVAL,
    ngay_con_lai INTEGER,
    gio_con_lai INTEGER,
    phut_con_lai INTEGER,
    trang_thai_countdown VARCHAR(50)
) AS $func$
DECLARE
    movie_record RECORD;
    current_time TIMESTAMP := NOW();
    release_date DATE;
    time_diff INTERVAL;
    days_left INTEGER;
    hours_left INTEGER;
    minutes_left INTEGER;
    status_text VARCHAR(50);
BEGIN
    -- Lấy thông tin phim
    SELECT p.id_phim, p.ten_phim, p.ngay_phat_hanh, p.trang_thai
    INTO movie_record
    FROM phim p
    WHERE p.id_phim = p_id_phim;
    
    IF NOT FOUND THEN
        RETURN;
    END IF;
    
    release_date := movie_record.ngay_phat_hanh;
    time_diff := release_date::TIMESTAMP - current_time;
    
    -- Tính toán thời gian còn lại
    days_left := EXTRACT(DAY FROM time_diff);
    hours_left := EXTRACT(HOUR FROM time_diff);
    minutes_left := EXTRACT(MINUTE FROM time_diff);
    
    -- Xác định trạng thái countdown
    IF days_left < 0 THEN
        status_text := 'DA_PHAT_HANH';
    ELSIF days_left = 0 AND hours_left <= 0 THEN
        status_text := 'PHAT_HANH_HOM_NAY';
    ELSIF days_left = 0 THEN
        status_text := 'PHAT_HANH_HOM_NAY';
    ELSIF days_left = 1 THEN
        status_text := 'PHAT_HANH_NGAY_MAI';
    ELSIF days_left <= 7 THEN
        status_text := 'PHAT_HANH_TRONG_TUAN';
    ELSE
        status_text := 'PHAT_HANH_SAU';
    END IF;
    
    -- Trả về kết quả
    id_phim := movie_record.id_phim;
    ten_phim := movie_record.ten_phim;
    ngay_phat_hanh := release_date;
    thoi_gian_con_lai := time_diff;
    ngay_con_lai := days_left;
    gio_con_lai := hours_left;
    phut_con_lai := minutes_left;
    trang_thai_countdown := status_text;
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- 4. Function lấy danh sách phim SẮP_CHIẾU với countdown
CREATE OR REPLACE FUNCTION get_upcoming_movies_with_countdown()
RETURNS TABLE(
    id_phim INTEGER,
    ten_phim VARCHAR(255),
    poster_url VARCHAR(500),
    the_loai VARCHAR(100),
    thoi_luong INTEGER,
    ngay_phat_hanh DATE,
    ngay_con_lai INTEGER,
    gio_con_lai INTEGER,
    phut_con_lai INTEGER,
    trang_thai_countdown VARCHAR(50),
    so_luong_suat_chieu BIGINT
) AS $func$
BEGIN
    RETURN QUERY
    SELECT 
        p.id_phim,
        p.ten_phim,
        p.poster_url,
        p.the_loai,
        p.thoi_luong,
        p.ngay_phat_hanh,
        cd.ngay_con_lai,
        cd.gio_con_lai,
        cd.phut_con_lai,
        cd.trang_thai_countdown,
        COUNT(sc.id_suat_chieu) as so_luong_suat_chieu
    FROM phim p
    JOIN get_countdown_to_release(p.id_phim) cd ON p.id_phim = cd.id_phim
    LEFT JOIN suat_chieu sc ON p.id_phim = sc.id_phim
        AND sc.ngay_chieu BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '6 days')
    WHERE p.trang_thai = 'SAP_CHIEU'
    GROUP BY p.id_phim, p.ten_phim, p.poster_url, p.the_loai, p.thoi_luong, 
             p.ngay_phat_hanh, cd.ngay_con_lai, cd.gio_con_lai, cd.phut_con_lai, cd.trang_thai_countdown
    ORDER BY p.ngay_phat_hanh ASC, p.ten_phim;
END;
$func$ LANGUAGE plpgsql;

-- 5. Function quản lý danh sách yêu thích
CREATE OR REPLACE FUNCTION manage_wishlist(
    p_action VARCHAR(20), -- 'ADD', 'REMOVE', 'GET'
    p_id_nguoi_dung INTEGER,
    p_id_phim INTEGER DEFAULT NULL
)
RETURNS TABLE(
    action_result VARCHAR(100),
    wishlist_count INTEGER,
    movie_info TEXT
) AS $func$
DECLARE
    movie_name VARCHAR(255);
    current_count INTEGER;
BEGIN
    -- Lấy tên phim nếu có
    IF p_id_phim IS NOT NULL THEN
        SELECT ten_phim INTO movie_name
        FROM phim 
        WHERE id_phim = p_id_phim;
    END IF;
    
    CASE p_action
        WHEN 'ADD' THEN
            -- Thêm vào danh sách yêu thích
            INSERT INTO danh_sach_yeu_thich (id_nguoi_dung, id_phim, trang_thai)
            VALUES (p_id_nguoi_dung, p_id_phim, 'ACTIVE')
            ON CONFLICT (id_nguoi_dung, id_phim) 
            DO UPDATE SET trang_thai = 'ACTIVE', ngay_them = CURRENT_TIMESTAMP;
            
            action_result := 'Da them "' || movie_name || '" vao danh sach yeu thich';
            
        WHEN 'REMOVE' THEN
            -- Xóa khỏi danh sách yêu thích
            UPDATE danh_sach_yeu_thich 
            SET trang_thai = 'INACTIVE'
            WHERE id_nguoi_dung = p_id_nguoi_dung AND id_phim = p_id_phim;
            
            action_result := 'Da xoa "' || movie_name || '" khoi danh sach yeu thich';
            
        WHEN 'GET' THEN
            -- Lấy danh sách yêu thích
            action_result := 'Lay danh sach yeu thich thanh cong';
            
        ELSE
            action_result := 'Action khong hop le';
    END CASE;
    
    -- Đếm số lượng trong wishlist
    SELECT COUNT(*) INTO current_count
    FROM danh_sach_yeu_thich 
    WHERE id_nguoi_dung = p_id_nguoi_dung AND trang_thai = 'ACTIVE';
    
    wishlist_count := current_count;
    movie_info := movie_name;
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- 6. Function lấy danh sách yêu thích với thông tin chi tiết
CREATE OR REPLACE FUNCTION get_user_wishlist_with_details(p_id_nguoi_dung INTEGER)
RETURNS TABLE(
    id_phim INTEGER,
    ten_phim VARCHAR(255),
    poster_url VARCHAR(500),
    the_loai VARCHAR(100),
    thoi_luong INTEGER,
    ngay_phat_hanh DATE,
    ngay_con_lai INTEGER,
    gio_con_lai INTEGER,
    phut_con_lai INTEGER,
    trang_thai_countdown VARCHAR(50),
    ngay_them_wishlist TIMESTAMP,
    so_luong_suat_chieu BIGINT
) AS $func$
BEGIN
    RETURN QUERY
    SELECT 
        p.id_phim,
        p.ten_phim,
        p.poster_url,
        p.the_loai,
        p.thoi_luong,
        p.ngay_phat_hanh,
        cd.ngay_con_lai,
        cd.gio_con_lai,
        cd.phut_con_lai,
        cd.trang_thai_countdown,
        w.ngay_them as ngay_them_wishlist,
        COUNT(sc.id_suat_chieu) as so_luong_suat_chieu
    FROM danh_sach_yeu_thich w
    JOIN phim p ON w.id_phim = p.id_phim
    JOIN get_countdown_to_release(p.id_phim) cd ON p.id_phim = cd.id_phim
    LEFT JOIN suat_chieu sc ON p.id_phim = sc.id_phim
        AND sc.ngay_chieu BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '6 days')
    WHERE w.id_nguoi_dung = p_id_nguoi_dung 
        AND w.trang_thai = 'ACTIVE'
        AND p.trang_thai = 'SAP_CHIEU'
    GROUP BY p.id_phim, p.ten_phim, p.poster_url, p.the_loai, p.thoi_luong, 
             p.ngay_phat_hanh, cd.ngay_con_lai, cd.gio_con_lai, cd.phut_con_lai, 
             cd.trang_thai_countdown, w.ngay_them
    ORDER BY p.ngay_phat_hanh ASC, w.ngay_them DESC;
END;
$func$ LANGUAGE plpgsql;

-- 7. Function tự động cập nhật trạng thái phim khi đến ngày phát hành
CREATE OR REPLACE FUNCTION auto_update_movie_status()
RETURNS TABLE(
    updated_movies INTEGER,
    message TEXT
) AS $func$
DECLARE
    update_count INTEGER := 0;
BEGIN
    -- Cập nhật phim SAP_CHIEU thành DANG_CHIEU khi đến ngày phát hành
    UPDATE phim 
    SET trang_thai = 'DANG_CHIEU', ngay_cap_nhat = NOW()
    WHERE trang_thai = 'SAP_CHIEU' 
        AND ngay_phat_hanh <= CURRENT_DATE;
    
    GET DIAGNOSTICS update_count = ROW_COUNT;
    
    -- Trả về kết quả
    updated_movies := update_count;
    message := 'Da cap nhat ' || update_count || ' phim tu SAP_CHIEU sang DANG_CHIEU';
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- 8. Test các function
-- Test countdown cho phim SAP_CHIEU
SELECT * FROM get_upcoming_movies_with_countdown();

-- Test quản lý wishlist (giả sử user ID = 1, movie ID = 3)
SELECT * FROM manage_wishlist('ADD', 1, 3);
SELECT * FROM manage_wishlist('GET', 1);

-- Test lấy wishlist với chi tiết
SELECT * FROM get_user_wishlist_with_details(1);

-- Test auto update status
SELECT * FROM auto_update_movie_status();

-- 9. Tạo trigger tự động cập nhật trạng thái phim
CREATE OR REPLACE FUNCTION trigger_auto_update_movie_status()
RETURNS TRIGGER AS $trigger$
BEGIN
    -- Tự động cập nhật trạng thái phim mỗi khi có thay đổi
    PERFORM auto_update_movie_status();
    RETURN NULL;
END;
$trigger$ LANGUAGE plpgsql;

-- Tạo trigger trên bảng suat_chieu để tự động cập nhật
DROP TRIGGER IF EXISTS auto_update_movie_status_trigger ON suat_chieu;
CREATE TRIGGER auto_update_movie_status_trigger
    AFTER INSERT OR UPDATE ON suat_chieu
    FOR EACH STATEMENT
    EXECUTE FUNCTION trigger_auto_update_movie_status();

-- 10. Kiểm tra kết quả
SELECT 
    'FEATURES CREATED' as status,
    'Countdown timer and wishlist features have been successfully created!' as message;

