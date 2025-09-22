-- Tạo job tự động duy trì lịch chiếu 7 ngày
-- Chạy hàng ngày để đảm bảo luôn có 7 ngày suất chiếu

-- 1. Tạo function kiểm tra và cập nhật lịch tự động
CREATE OR REPLACE FUNCTION auto_maintain_schedule()
RETURNS VOID AS $func$
DECLARE
    current_date DATE := CURRENT_DATE;
    end_date DATE := current_date + INTERVAL '6 days';
    missing_days INTEGER;
    result_message TEXT;
BEGIN
    -- Kiểm tra số ngày thiếu suất chiếu
    SELECT COUNT(*) INTO missing_days
    FROM generate_series(current_date, end_date, '1 day'::INTERVAL) AS date_series
    WHERE NOT EXISTS (
        SELECT 1 FROM suat_chieu 
        WHERE ngay_chieu = date_series::DATE
    );
    
    IF missing_days > 0 THEN
        -- Có ngày thiếu, cập nhật lịch
        PERFORM maintain_rolling_schedule();
        
        -- Log kết quả
        INSERT INTO system_log (log_type, message, created_at)
        VALUES ('SCHEDULE_UPDATE', 'Auto updated schedule: ' || missing_days || ' missing days', NOW());
    END IF;
    
    -- Xóa suất chiếu cũ (quá 7 ngày) - xử lý foreign key constraint
    -- Xóa theo thứ tự: lich_su_khuyen_mai -> ve_phim -> suat_chieu
    
    -- Xóa lịch sử khuyến mãi liên quan đến vé phim của suất chiếu cũ
    DELETE FROM lich_su_khuyen_mai 
    WHERE id_ve_phim IN (
        SELECT vp.id_ve_phim 
        FROM ve_phim vp 
        JOIN suat_chieu sc ON vp.id_suat_chieu = sc.id_suat_chieu 
        WHERE sc.ngay_chieu < current_date
    );
    
    -- Xóa vé phim của suất chiếu cũ
    DELETE FROM ve_phim 
    WHERE id_suat_chieu IN (
        SELECT id_suat_chieu 
        FROM suat_chieu 
        WHERE ngay_chieu < current_date
    );
    
    -- Xóa suất chiếu cũ (quá 7 ngày)
    DELETE FROM suat_chieu WHERE ngay_chieu < current_date;
    
    -- Log việc dọn dẹp
    IF FOUND THEN
        INSERT INTO system_log (log_type, message, created_at)
        VALUES ('SCHEDULE_CLEANUP', 'Cleaned up old showtimes', NOW());
    END IF;
END;
$func$ LANGUAGE plpgsql;

-- 2. Tạo bảng log hệ thống (nếu chưa có)
CREATE TABLE IF NOT EXISTS system_log (
    id SERIAL PRIMARY KEY,
    log_type VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tạo function test lịch chiếu
CREATE OR REPLACE FUNCTION test_schedule_coverage()
RETURNS TABLE(
    date_range TEXT,
    total_days INTEGER,
    days_with_showtimes INTEGER,
    missing_days INTEGER,
    coverage_percentage NUMERIC
) AS $func$
DECLARE
    current_date DATE := CURRENT_DATE;
    end_date DATE := current_date + INTERVAL '6 days';
    total_days INTEGER := 7;
    days_with_showtimes INTEGER;
    missing_days INTEGER;
    coverage_percentage NUMERIC;
BEGIN
    -- Đếm số ngày có suất chiếu
    SELECT COUNT(DISTINCT ngay_chieu) INTO days_with_showtimes
    FROM suat_chieu
    WHERE ngay_chieu BETWEEN current_date AND end_date;
    
    missing_days := total_days - days_with_showtimes;
    coverage_percentage := (days_with_showtimes::NUMERIC / total_days::NUMERIC) * 100;
    
    date_range := current_date || ' to ' || end_date;
    total_days := total_days;
    days_with_showtimes := days_with_showtimes;
    missing_days := missing_days;
    coverage_percentage := coverage_percentage;
    
    RETURN NEXT;
END;
$func$ LANGUAGE plpgsql;

-- 4. Test các function
SELECT 'Testing auto_maintain_schedule...' as status;
SELECT auto_maintain_schedule();

SELECT 'Testing schedule coverage...' as status;
SELECT * FROM test_schedule_coverage();

-- 5. Kiểm tra kết quả
SELECT 
    'Current schedule status:' as info,
    ngay_chieu,
    COUNT(*) as so_suat_chieu,
    COUNT(DISTINCT id_phim) as so_phim,
    COUNT(DISTINCT id_phong_chieu) as so_phong
FROM suat_chieu
WHERE ngay_chieu BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '6 days')
GROUP BY ngay_chieu
ORDER BY ngay_chieu;

-- 6. Kiểm tra phim SAP_CHIEU
SELECT 
    'SAP_CHIEU movies status:' as info,
    p.trang_thai,
    COUNT(DISTINCT p.id_phim) as tong_phim,
    COUNT(DISTINCT sc.id_phim) as phim_co_suat_chieu,
    COUNT(sc.id_suat_chieu) as tong_suat_chieu
FROM phim p
LEFT JOIN suat_chieu sc ON p.id_phim = sc.id_phim
    AND sc.ngay_chieu BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '6 days')
WHERE p.trang_thai = 'SAP_CHIEU'
GROUP BY p.trang_thai;

-- 7. Hướng dẫn thiết lập cron job (PostgreSQL)
-- Để tự động chạy hàng ngày, bạn có thể:
-- 1. Sử dụng pg_cron extension (nếu có)
-- 2. Thiết lập cron job trên hệ thống
-- 3. Sử dụng scheduled job trong ứng dụng

-- Ví dụ cron job (chạy lúc 2:00 AM hàng ngày):
-- 0 2 * * * psql -h localhost -U your_username -d your_database -c "SELECT auto_maintain_schedule();"
