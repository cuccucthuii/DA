-- Tạo các tính năng nâng cao: Đánh giá phim, Thanh toán online, Khuyến mãi thông minh
-- Nâng cao trải nghiệm người dùng và tối ưu hóa doanh thu

-- ========================================
-- 1. HỆ THỐNG ĐÁNH GIÁ VÀ REVIEW PHIM
-- ========================================

-- Tạo bảng đánh giá phim
CREATE TABLE IF NOT EXISTS danh_gia_phim (
    id_danh_gia SERIAL PRIMARY KEY,
    id_nguoi_dung INTEGER NOT NULL,
    id_phim INTEGER NOT NULL,
    diem_danh_gia INTEGER NOT NULL CHECK (diem_danh_gia >= 1 AND diem_danh_gia <= 10),
    noi_dung_review TEXT,
    ngay_danh_gia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    trang_thai VARCHAR(20) DEFAULT 'ACTIVE',
    so_luong_thich INTEGER DEFAULT 0,
    FOREIGN KEY (id_nguoi_dung) REFERENCES nguoi_dung(id_nguoi_dung) ON DELETE CASCADE,
    FOREIGN KEY (id_phim) REFERENCES phim(id_phim) ON DELETE CASCADE,
    UNIQUE(id_nguoi_dung, id_phim)
);

-- Tạo bảng thích/bỏ thích review
CREATE TABLE IF NOT EXISTS thich_review (
    id_thich SERIAL PRIMARY KEY,
    id_danh_gia INTEGER NOT NULL,
    id_nguoi_dung INTEGER NOT NULL,
    loai_thich VARCHAR(10) NOT NULL CHECK (loai_thich IN ('THICH', 'KHONG_THICH')),
    ngay_thich TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_danh_gia) REFERENCES danh_gia_phim(id_danh_gia) ON DELETE CASCADE,
    FOREIGN KEY (id_nguoi_dung) REFERENCES nguoi_dung(id_nguoi_dung) ON DELETE CASCADE,
    UNIQUE(id_danh_gia, id_nguoi_dung)
);

-- Tạo index cho tối ưu hiệu suất
CREATE INDEX IF NOT EXISTS idx_danh_gia_phim ON danh_gia_phim(id_phim);
CREATE INDEX IF NOT EXISTS idx_danh_gia_user ON danh_gia_phim(id_nguoi_dung);
CREATE INDEX IF NOT EXISTS idx_danh_gia_diem ON danh_gia_phim(diem_danh_gia);
CREATE INDEX IF NOT EXISTS idx_thich_review ON thich_review(id_danh_gia);

-- Function tính điểm trung bình phim
CREATE OR REPLACE FUNCTION calculate_movie_rating(p_id_phim INTEGER)
RETURNS TABLE(
    id_phim INTEGER,
    ten_phim VARCHAR(255),
    diem_trung_binh NUMERIC(3,2),
    tong_danh_gia INTEGER,
    phan_bo_diem JSONB
) AS $func$
DECLARE
    movie_name VARCHAR(255);
    avg_rating NUMERIC(3,2);
    total_reviews INTEGER;
    rating_distribution JSONB;
BEGIN
    -- Lấy tên phim
    SELECT ten_phim INTO movie_name
    FROM phim 
    WHERE id_phim = p_id_phim;
    
    -- Tính điểm trung bình
    SELECT 
        ROUND(AVG(diem_danh_gia), 2),
        COUNT(*)
    INTO avg_rating, total_reviews
    FROM danh_gia_phim 
    WHERE id_phim = p_id_phim AND trang_thai = 'ACTIVE';
    
    -- Tính phân bố điểm
    SELECT jsonb_object_agg(
        diem_danh_gia::text, 
        so_luong
    ) INTO rating_distribution
    FROM (
        SELECT 
            diem_danh_gia,
            COUNT(*) as so_luong
        FROM danh_gia_phim 
        WHERE id_phim = p_id_phim AND trang_thai = 'ACTIVE'
        GROUP BY diem_danh_gia
        ORDER BY diem_danh_gia
    ) sub;
    
    -- Trả về kết quả
    id_phim := p_id_phim;
    ten_phim := movie_name;
    diem_trung_binh := COALESCE(avg_rating, 0);
    tong_danh_gia := COALESCE(total_reviews, 0);
    phan_bo_diem := COALESCE(rating_distribution, '{}'::jsonb);
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- Function lấy review phim với thông tin chi tiết
CREATE OR REPLACE FUNCTION get_movie_reviews(
    p_id_phim INTEGER,
    p_limit INTEGER DEFAULT 10,
    p_offset INTEGER DEFAULT 0
)
RETURNS TABLE(
    id_danh_gia INTEGER,
    ten_nguoi_dung VARCHAR(255),
    avatar_url VARCHAR(500),
    diem_danh_gia INTEGER,
    noi_dung_review TEXT,
    ngay_danh_gia TIMESTAMP,
    so_luong_thich INTEGER,
    da_thich BOOLEAN
) AS $func$
BEGIN
    RETURN QUERY
    SELECT 
        dg.id_danh_gia,
        nd.ten_nguoi_dung,
        nd.avatar_url,
        dg.diem_danh_gia,
        dg.noi_dung_review,
        dg.ngay_danh_gia,
        dg.so_luong_thich,
        CASE WHEN tr.id_thich IS NOT NULL THEN TRUE ELSE FALSE END as da_thich
    FROM danh_gia_phim dg
    JOIN nguoi_dung nd ON dg.id_nguoi_dung = nd.id_nguoi_dung
    LEFT JOIN thich_review tr ON dg.id_danh_gia = tr.id_danh_gia 
        AND tr.loai_thich = 'THICH'
    WHERE dg.id_phim = p_id_phim 
        AND dg.trang_thai = 'ACTIVE'
    ORDER BY dg.so_luong_thich DESC, dg.ngay_danh_gia DESC
    LIMIT p_limit OFFSET p_offset;
END;
$func$ LANGUAGE plpgsql;

-- ========================================
-- 2. HỆ THỐNG THANH TOÁN ONLINE
-- ========================================

-- Tạo bảng giao dịch thanh toán
CREATE TABLE IF NOT EXISTS giao_dich_thanh_toan (
    id_giao_dich SERIAL PRIMARY KEY,
    ma_giao_dich VARCHAR(50) UNIQUE NOT NULL,
    id_nguoi_dung INTEGER NOT NULL,
    tong_tien DECIMAL(15,2) NOT NULL,
    loai_thanh_toan VARCHAR(20) NOT NULL CHECK (loai_thanh_toan IN ('VNPAY', 'MOMO', 'ZALOPAY', 'BANKING', 'CASH')),
    trang_thai VARCHAR(20) DEFAULT 'PENDING' CHECK (trang_thai IN ('PENDING', 'SUCCESS', 'FAILED', 'CANCELLED')),
    thong_tin_thanh_toan JSONB,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_nguoi_dung) REFERENCES nguoi_dung(id_nguoi_dung) ON DELETE CASCADE
);

-- Tạo bảng chi tiết giao dịch (liên kết với vé phim)
CREATE TABLE IF NOT EXISTS chi_tiet_giao_dich (
    id_chi_tiet SERIAL PRIMARY KEY,
    id_giao_dich INTEGER NOT NULL,
    id_ve_phim INTEGER NOT NULL,
    gia_ve DECIMAL(10,2) NOT NULL,
    so_luong INTEGER DEFAULT 1,
    FOREIGN KEY (id_giao_dich) REFERENCES giao_dich_thanh_toan(id_giao_dich) ON DELETE CASCADE,
    FOREIGN KEY (id_ve_phim) REFERENCES ve_phim(id_ve_phim) ON DELETE CASCADE
);

-- Function tạo giao dịch thanh toán
CREATE OR REPLACE FUNCTION create_payment_transaction(
    p_id_nguoi_dung INTEGER,
    p_tong_tien DECIMAL(15,2),
    p_loai_thanh_toan VARCHAR(20),
    p_danh_sach_ve INTEGER[]
)
RETURNS TABLE(
    id_giao_dich INTEGER,
    ma_giao_dich VARCHAR(50),
    payment_url TEXT,
    message TEXT
) AS $func$
DECLARE
    transaction_id INTEGER;
    transaction_code VARCHAR(50);
    payment_url TEXT;
    result_message TEXT;
    ve_id INTEGER;
BEGIN
    -- Tạo mã giao dịch duy nhất
    transaction_code := 'TXN_' || EXTRACT(EPOCH FROM NOW())::BIGINT || '_' || p_id_nguoi_dung;
    
    -- Tạo giao dịch
    INSERT INTO giao_dich_thanh_toan (
        ma_giao_dich, id_nguoi_dung, tong_tien, loai_thanh_toan, trang_thai
    ) VALUES (
        transaction_code, p_id_nguoi_dung, p_tong_tien, p_loai_thanh_toan, 'PENDING'
    ) RETURNING id_giao_dich INTO transaction_id;
    
    -- Thêm chi tiết giao dịch
    FOREACH ve_id IN ARRAY p_danh_sach_ve
    LOOP
        INSERT INTO chi_tiet_giao_dich (id_giao_dich, id_ve_phim, gia_ve)
        SELECT transaction_id, ve_id, gia_ve
        FROM ve_phim 
        WHERE id_ve_phim = ve_id;
    END LOOP;
    
    -- Tạo URL thanh toán (giả lập)
    CASE p_loai_thanh_toan
        WHEN 'VNPAY' THEN
            payment_url := 'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html?vnp_Amount=' || 
                          (p_tong_tien * 100)::INTEGER || 
                          '&vnp_TxnRef=' || transaction_code;
        WHEN 'MOMO' THEN
            payment_url := 'https://test-payment.momo.vn/v2/gateway/api/create?requestId=' || transaction_code;
        WHEN 'ZALOPAY' THEN
            payment_url := 'https://sb-openapi.zalopay.vn/v2/create?app_id=2553&app_trans_id=' || transaction_code;
        ELSE
            payment_url := 'CASH_PAYMENT';
    END CASE;
    
    result_message := 'Tao giao dich thanh toan thanh cong';
    
    -- Trả về kết quả
    id_giao_dich := transaction_id;
    ma_giao_dich := transaction_code;
    payment_url := payment_url;
    message := result_message;
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- Function cập nhật trạng thái thanh toán
CREATE OR REPLACE FUNCTION update_payment_status(
    p_ma_giao_dich VARCHAR(50),
    p_trang_thai VARCHAR(20),
    p_thong_tin_bo_sung JSONB DEFAULT NULL
)
RETURNS TABLE(
    success BOOLEAN,
    message TEXT
) AS $func$
DECLARE
    transaction_exists BOOLEAN;
    result_message TEXT;
BEGIN
    -- Kiểm tra giao dịch tồn tại
    SELECT EXISTS(
        SELECT 1 FROM giao_dich_thanh_toan 
        WHERE ma_giao_dich = p_ma_giao_dich
    ) INTO transaction_exists;
    
    IF NOT transaction_exists THEN
        success := FALSE;
        message := 'Giao dich khong ton tai';
        RETURN NEXT;
        RETURN;
    END IF;
    
    -- Cập nhật trạng thái
    UPDATE giao_dich_thanh_toan 
    SET 
        trang_thai = p_trang_thai,
        thong_tin_thanh_toan = COALESCE(p_thong_tin_bo_sung, thong_tin_thanh_toan),
        ngay_cap_nhat = CURRENT_TIMESTAMP
    WHERE ma_giao_dich = p_ma_giao_dich;
    
    -- Nếu thanh toán thành công, cập nhật trạng thái vé
    IF p_trang_thai = 'SUCCESS' THEN
        UPDATE ve_phim 
        SET trang_thai = 'DA_DAT'
        WHERE id_ve_phim IN (
            SELECT ctdt.id_ve_phim
            FROM chi_tiet_giao_dich ctdt
            JOIN giao_dich_thanh_toan gdt ON ctdt.id_giao_dich = gdt.id_giao_dich
            WHERE gdt.ma_giao_dich = p_ma_giao_dich
        );
    END IF;
    
    success := TRUE;
    message := 'Cap nhat trang thai thanh toan thanh cong';
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- ========================================
-- 3. HỆ THỐNG KHUYẾN MÃI THÔNG MINH
-- ========================================

-- Tạo bảng khuyến mãi thông minh
CREATE TABLE IF NOT EXISTS khuyen_mai_thong_minh (
    id_khuyen_mai SERIAL PRIMARY KEY,
    ten_khuyen_mai VARCHAR(255) NOT NULL,
    loai_khuyen_mai VARCHAR(30) NOT NULL CHECK (loai_khuyen_mai IN ('PERCENTAGE', 'FIXED_AMOUNT', 'BUY_X_GET_Y', 'TIME_BASED', 'USER_BASED')),
    gia_tri_khuyen_mai DECIMAL(10,2) NOT NULL,
    dieu_kien_ap_dung JSONB,
    thoi_gian_bat_dau TIMESTAMP NOT NULL,
    thoi_gian_ket_thuc TIMESTAMP NOT NULL,
    trang_thai VARCHAR(20) DEFAULT 'ACTIVE' CHECK (trang_thai IN ('ACTIVE', 'INACTIVE', 'EXPIRED')),
    so_luong_su_dung INTEGER DEFAULT 0,
    gioi_han_su_dung INTEGER,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tạo bảng lịch sử sử dụng khuyến mãi
CREATE TABLE IF NOT EXISTS lich_su_khuyen_mai_thong_minh (
    id_lich_su SERIAL PRIMARY KEY,
    id_khuyen_mai INTEGER NOT NULL,
    id_nguoi_dung INTEGER NOT NULL,
    id_giao_dich INTEGER,
    gia_tri_giam DECIMAL(10,2) NOT NULL,
    ngay_su_dung TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_khuyen_mai) REFERENCES khuyen_mai_thong_minh(id_khuyen_mai) ON DELETE CASCADE,
    FOREIGN KEY (id_nguoi_dung) REFERENCES nguoi_dung(id_nguoi_dung) ON DELETE CASCADE,
    FOREIGN KEY (id_giao_dich) REFERENCES giao_dich_thanh_toan(id_giao_dich) ON DELETE SET NULL
);

-- Function tính toán khuyến mãi thông minh
CREATE OR REPLACE FUNCTION calculate_smart_promotion(
    p_id_nguoi_dung INTEGER,
    p_tong_tien DECIMAL(15,2),
    p_danh_sach_ve INTEGER[]
)
RETURNS TABLE(
    id_khuyen_mai INTEGER,
    ten_khuyen_mai VARCHAR(255),
    loai_khuyen_mai VARCHAR(30),
    gia_tri_giam DECIMAL(10,2),
    tien_thanh_toan DECIMAL(15,2),
    dieu_kien_ap_dung JSONB,
    message TEXT
) AS $func$
DECLARE
    user_record RECORD;
    promotion_record RECORD;
    best_discount DECIMAL(10,2) := 0;
    best_promotion_id INTEGER;
    final_amount DECIMAL(15,2);
    condition_met BOOLEAN;
    result_message TEXT;
BEGIN
    -- Lấy thông tin người dùng
    SELECT 
        id_nguoi_dung,
        ten_nguoi_dung,
        ngay_dang_ky,
        loai_tai_khoan,
        diem_tich_luy
    INTO user_record
    FROM nguoi_dung 
    WHERE id_nguoi_dung = p_id_nguoi_dung;
    
    -- Tìm khuyến mãi tốt nhất
    FOR promotion_record IN
        SELECT 
            km.id_khuyen_mai,
            km.ten_khuyen_mai,
            km.loai_khuyen_mai,
            km.gia_tri_khuyen_mai,
            km.dieu_kien_ap_dung,
            km.gioi_han_su_dung,
            km.so_luong_su_dung
        FROM khuyen_mai_thong_minh km
        WHERE km.trang_thai = 'ACTIVE'
            AND km.thoi_gian_bat_dau <= CURRENT_TIMESTAMP
            AND km.thoi_gian_ket_thuc >= CURRENT_TIMESTAMP
            AND (km.gioi_han_su_dung IS NULL OR km.so_luong_su_dung < km.gioi_han_su_dung)
        ORDER BY km.gia_tri_khuyen_mai DESC
    LOOP
        condition_met := TRUE;
        
        -- Kiểm tra điều kiện áp dụng
        IF promotion_record.dieu_kien_ap_dung IS NOT NULL THEN
            -- Kiểm tra điều kiện số tiền tối thiểu
            IF (promotion_record.dieu_kien_ap_dung->>'min_amount')::DECIMAL IS NOT NULL THEN
                IF p_tong_tien < (promotion_record.dieu_kien_ap_dung->>'min_amount')::DECIMAL THEN
                    condition_met := FALSE;
                END IF;
            END IF;
            
            -- Kiểm tra điều kiện loại tài khoản
            IF (promotion_record.dieu_kien_ap_dung->>'user_type') IS NOT NULL THEN
                IF user_record.loai_tai_khoan != (promotion_record.dieu_kien_ap_dung->>'user_type') THEN
                    condition_met := FALSE;
                END IF;
            END IF;
            
            -- Kiểm tra điều kiện thời gian đăng ký
            IF (promotion_record.dieu_kien_ap_dung->>'min_registration_days') IS NOT NULL THEN
                IF EXTRACT(DAY FROM (CURRENT_DATE - user_record.ngay_dang_ky::DATE)) < 
                   (promotion_record.dieu_kien_ap_dung->>'min_registration_days')::INTEGER THEN
                    condition_met := FALSE;
                END IF;
            END IF;
        END IF;
        
        -- Nếu điều kiện được thỏa mãn, tính toán giảm giá
        IF condition_met THEN
            CASE promotion_record.loai_khuyen_mai
                WHEN 'PERCENTAGE' THEN
                    IF (promotion_record.gia_tri_khuyen_mai * p_tong_tien / 100) > best_discount THEN
                        best_discount := promotion_record.gia_tri_khuyen_mai * p_tong_tien / 100;
                        best_promotion_id := promotion_record.id_khuyen_mai;
                    END IF;
                WHEN 'FIXED_AMOUNT' THEN
                    IF promotion_record.gia_tri_khuyen_mai > best_discount THEN
                        best_discount := promotion_record.gia_tri_khuyen_mai;
                        best_promotion_id := promotion_record.id_khuyen_mai;
                    END IF;
                WHEN 'BUY_X_GET_Y' THEN
                    -- Logic cho khuyến mãi mua X tặng Y
                    IF promotion_record.gia_tri_khuyen_mai > best_discount THEN
                        best_discount := promotion_record.gia_tri_khuyen_mai;
                        best_promotion_id := promotion_record.id_khuyen_mai;
                    END IF;
            END CASE;
        END IF;
    END LOOP;
    
    -- Tính toán kết quả cuối cùng
    final_amount := p_tong_tien - best_discount;
    IF final_amount < 0 THEN
        final_amount := 0;
    END IF;
    
    -- Tạo thông báo
    IF best_promotion_id IS NOT NULL THEN
        SELECT 
            ten_khuyen_mai,
            loai_khuyen_mai,
            gia_tri_khuyen_mai,
            dieu_kien_ap_dung
        INTO promotion_record
        FROM khuyen_mai_thong_minh 
        WHERE id_khuyen_mai = best_promotion_id;
        
        result_message := 'Ap dung khuyen mai: ' || promotion_record.ten_khuyen_mai;
    ELSE
        result_message := 'Khong co khuyen mai nao phu hop';
    END IF;
    
    -- Trả về kết quả
    id_khuyen_mai := best_promotion_id;
    ten_khuyen_mai := COALESCE(promotion_record.ten_khuyen_mai, '');
    loai_khuyen_mai := COALESCE(promotion_record.loai_khuyen_mai, '');
    gia_tri_giam := best_discount;
    tien_thanh_toan := final_amount;
    dieu_kien_ap_dung := COALESCE(promotion_record.dieu_kien_ap_dung, '{}'::jsonb);
    message := result_message;
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- Function áp dụng khuyến mãi
CREATE OR REPLACE FUNCTION apply_promotion(
    p_id_khuyen_mai INTEGER,
    p_id_nguoi_dung INTEGER,
    p_id_giao_dich INTEGER,
    p_gia_tri_giam DECIMAL(10,2)
)
RETURNS TABLE(
    success BOOLEAN,
    message TEXT
) AS $func$
BEGIN
    -- Ghi lại lịch sử sử dụng khuyến mãi
    INSERT INTO lich_su_khuyen_mai_thong_minh (
        id_khuyen_mai, id_nguoi_dung, id_giao_dich, gia_tri_giam
    ) VALUES (
        p_id_khuyen_mai, p_id_nguoi_dung, p_id_giao_dich, p_gia_tri_giam
    );
    
    -- Cập nhật số lượng sử dụng
    UPDATE khuyen_mai_thong_minh 
    SET so_luong_su_dung = so_luong_su_dung + 1
    WHERE id_khuyen_mai = p_id_khuyen_mai;
    
    success := TRUE;
    message := 'Ap dung khuyen mai thanh cong';
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- ========================================
-- 4. TRIGGER VÀ FUNCTION HỖ TRỢ
-- ========================================

-- Trigger cập nhật số lượng thích review
CREATE OR REPLACE FUNCTION update_review_likes()
RETURNS TRIGGER AS $trigger$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.loai_thich = 'THICH' THEN
            UPDATE danh_gia_phim 
            SET so_luong_thich = so_luong_thich + 1
            WHERE id_danh_gia = NEW.id_danh_gia;
        END IF;
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.loai_thich != NEW.loai_thich THEN
            IF NEW.loai_thich = 'THICH' THEN
                UPDATE danh_gia_phim 
                SET so_luong_thich = so_luong_thich + 1
                WHERE id_danh_gia = NEW.id_danh_gia;
            ELSE
                UPDATE danh_gia_phim 
                SET so_luong_thich = so_luong_thich - 1
                WHERE id_danh_gia = NEW.id_danh_gia;
            END IF;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.loai_thich = 'THICH' THEN
            UPDATE danh_gia_phim 
            SET so_luong_thich = so_luong_thich - 1
            WHERE id_danh_gia = OLD.id_danh_gia;
        END IF;
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$trigger$ LANGUAGE plpgsql;

-- Tạo trigger
DROP TRIGGER IF EXISTS trigger_update_review_likes ON thich_review;
CREATE TRIGGER trigger_update_review_likes
    AFTER INSERT OR UPDATE OR DELETE ON thich_review
    FOR EACH ROW
    EXECUTE FUNCTION update_review_likes();

-- ========================================
-- 5. DỮ LIỆU MẪU VÀ TEST
-- ========================================

-- Thêm dữ liệu mẫu cho khuyến mãi
INSERT INTO khuyen_mai_thong_minh (
    ten_khuyen_mai, loai_khuyen_mai, gia_tri_khuyen_mai, 
    dieu_kien_ap_dung, thoi_gian_bat_dau, thoi_gian_ket_thuc, gioi_han_su_dung
) VALUES 
(
    'Giảm 10% cho đơn hàng trên 200k', 
    'PERCENTAGE', 
    10.00,
    '{"min_amount": 200000}'::jsonb,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP + INTERVAL '30 days',
    1000
),
(
    'Giảm 50k cho thành viên VIP', 
    'FIXED_AMOUNT', 
    50000.00,
    '{"user_type": "VIP", "min_amount": 100000}'::jsonb,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP + INTERVAL '30 days',
    500
),
(
    'Giảm 20% cho khách hàng mới', 
    'PERCENTAGE', 
    20.00,
    '{"min_registration_days": 0, "max_registration_days": 7}'::jsonb,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP + INTERVAL '30 days',
    200
);

-- Test các function
SELECT 'TESTING ADVANCED FEATURES' as status;

-- Test đánh giá phim
SELECT * FROM calculate_movie_rating(1);

-- Test thanh toán
SELECT * FROM create_payment_transaction(1, 150000.00, 'VNPAY', ARRAY[1,2,3]);

-- Test khuyến mãi thông minh
SELECT * FROM calculate_smart_promotion(1, 250000.00, ARRAY[1,2,3]);

-- Kiểm tra kết quả
SELECT 
    'ADVANCED FEATURES CREATED' as status,
    'Movie rating, payment system, and smart promotion features have been successfully created!' as message;

