-- =====================================================
-- CREATE SEQUENCES
-- =====================================================
CREATE SEQUENCE IF NOT EXISTS vai_tro_id_role_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS rap_chieu_id_rap_chieu_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS phong_chieu_id_phong_chieu_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS phim_id_phim_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS the_loai_id_the_loai_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS dao_dien_id_dao_dien_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS dien_vien_id_dien_vien_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS hinh_anh_id_hinh_anh_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS trailer_id_trailer_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS khach_hang_id_khach_hang_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS nhan_vien_id_nhan_vien_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS tai_khoan_nguoi_dung_id_user_account_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS tai_khoan_xa_hoi_id_tai_khoan_xa_hoi_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS voucher_id_voucher_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS hoa_don_id_hoa_don_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS thanh_toan_id_thanh_toan_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS ghe_ngoi_id_ghe_ngoi_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS suat_chieu_id_suat_chieu_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS ve_phim_id_ve_phim_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS combo_an_uong_id_combo_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS danh_gia_phim_id_danh_gia_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS checkin_ve_id_checkin_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS otp_codes_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS review_images_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS review_replies_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS email_templates_id_template_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS email_history_id_email_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS avatars_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS chien_dich_khuyen_mai_id_chien_dich_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS khuyen_mai_id_khuyen_mai_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS khuyen_mai_doi_tuong_id_doi_tuong_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS lich_su_khuyen_mai_id_lich_su_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS review_media_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS review_tags_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS user_badges_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS ai_summaries_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS quy_tac_diem_thuong_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS lich_su_diem_thuong_id_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS phong_chat_id_phong_chat_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS tin_nhan_chat_id_tin_nhan_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE IF NOT EXISTS phong_chat_nhan_vien_id_phong_chat_nhan_vien_seq START WITH 1 INCREMENT BY 1;

-- ========================================
-- TẠO CÁC BẢNG
-- ========================================

-- Bảng 1: Bảng vai trò
CREATE TABLE IF NOT EXISTS vai_tro
(
    id_role     SERIAL PRIMARY KEY,
    ten_vai_tro VARCHAR(100) NOT NULL UNIQUE,
    trang_thai  VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG'))
);

-- Bảng 2: Bảng rạp chiếu
CREATE TABLE IF NOT EXISTS rap_chieu
(
    id_rap_chieu   SERIAL PRIMARY KEY,
    ten_rap_chieu  VARCHAR(100) NOT NULL UNIQUE,
    dia_chi        VARCHAR(255) NOT NULL,
    khu_vuc        VARCHAR(100),
    thanh_pho      VARCHAR(100),
    trang_thai     VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG', 'BAO_TRI')),
    so_dien_thoai  VARCHAR(10)  NOT NULL CHECK (so_dien_thoai ~ '^[0-9]{10}$'),
    mo_ta          TEXT,
    ngay_tao       TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat  TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    so_phong_chieu INTEGER     DEFAULT 0,
    tong_so_ghe    INTEGER     DEFAULT 0
);

-- Bảng 3: Bảng phòng chiếu
CREATE TABLE IF NOT EXISTS phong_chieu
(
    id_phong_chieu  SERIAL PRIMARY KEY,
    ten_phong_chieu VARCHAR(100)   NOT NULL,
    dien_tich_phong DECIMAL(10, 2) NOT NULL CHECK (dien_tich_phong > 0),
    trang_thai      VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG', 'BAO_TRI')),
    id_rap_chieu    INT            NOT NULL REFERENCES rap_chieu (id_rap_chieu) ON DELETE CASCADE
);

-- Bảng 4: Bảng phim
CREATE TABLE IF NOT EXISTS phim
(
    id_phim             SERIAL PRIMARY KEY,
    ten_phim            VARCHAR(100)   NOT NULL,
    mo_ta               TEXT,
    thoi_luong          INT            NOT NULL CHECK (thoi_luong > 0),
    ngay_phat_hanh      DATE           NOT NULL CHECK (ngay_phat_hanh <= CURRENT_DATE + INTERVAL '1 year'),
    trang_thai          VARCHAR(20)             DEFAULT 'DANG_CHIEU'
        CHECK (trang_thai IN ('DANG_CHIEU', 'SAP_CHIEU', 'NGUNG_CHIEU')),
    dinh_dang           VARCHAR(50)    NOT NULL CHECK (dinh_dang IN ('2D', '3D', '4D', 'IMAX')),
    ngay_tao            DATE           NOT NULL CHECK (ngay_tao <= CURRENT_DATE),
    tuoi_gioi_han       VARCHAR(10)    NOT NULL DEFAULT 'P'
        CHECK (tuoi_gioi_han IN ('P', 'T13', 'T16', 'T18')),
    nam_san_xuat        INTEGER        NOT NULL DEFAULT EXTRACT(YEAR FROM CURRENT_DATE),
    do_pho_bien         VARCHAR(20)             DEFAULT 'PHO_BIEN'
        CHECK (do_pho_bien IN ('PHO_BIEN', 'IT_PHO_BIEN', 'DAC_BIET')),
    gia_ve_co_ban       DECIMAL(10, 2) NOT NULL DEFAULT 50000.00,
    ngay_cap_nhat       TIMESTAMP               DEFAULT CURRENT_TIMESTAMP,
    luot_xem            INTEGER                 DEFAULT 0,
    danh_gia_trung_binh DECIMAL(3, 2)           DEFAULT 0.00,
    CONSTRAINT phim_ten_phim_nam_san_xuat_unique UNIQUE (ten_phim, nam_san_xuat)
);

-- Tạo index để tối ưu hiệu suất truy vấn
CREATE INDEX idx_phim_ten_nam ON phim (ten_phim, nam_san_xuat);

-- Bảng 5: Bảng thể loại
CREATE TABLE IF NOT EXISTS the_loai
(
    id_the_loai  SERIAL PRIMARY KEY,
    ten_the_loai VARCHAR(100) NOT NULL UNIQUE
);

-- Bảng 6: Bảng phim thể loại
CREATE TABLE IF NOT EXISTS phim_the_loai
(
    id_phim          INT REFERENCES phim (id_phim) ON DELETE CASCADE,
    id_the_loai_phim INT REFERENCES the_loai (id_the_loai) ON DELETE CASCADE,
    PRIMARY KEY (id_phim, id_the_loai_phim)
);

CREATE INDEX idx_phim_theloai_phim ON phim_the_loai (id_phim);

-- Bảng 7: Bảng đạo diễn
CREATE TABLE IF NOT EXISTS dao_dien
(
    id_dao_dien  SERIAL PRIMARY KEY,
    ten_dao_dien VARCHAR(100) NOT NULL
);

-- Bảng 8: Bảng phim đạo diễn
CREATE TABLE IF NOT EXISTS phim_dao_dien
(
    id_phim     INT REFERENCES phim (id_phim) ON DELETE CASCADE,
    id_dao_dien INT REFERENCES dao_dien (id_dao_dien) ON DELETE CASCADE,
    PRIMARY KEY (id_phim, id_dao_dien)
);

CREATE INDEX idx_phim_daodien_phim ON phim_dao_dien (id_phim);

-- Bảng 9: Bảng diễn viên
CREATE TABLE IF NOT EXISTS dien_vien
(
    id_dien_vien  SERIAL PRIMARY KEY,
    ten_dien_vien VARCHAR(100) NOT NULL
);

-- Bảng 10: Bảng phim diễn viên
CREATE TABLE IF NOT EXISTS phim_dien_vien
(
    id_phim      INT REFERENCES phim (id_phim) ON DELETE CASCADE,
    id_dien_vien INT REFERENCES dien_vien (id_dien_vien) ON DELETE CASCADE,
    PRIMARY KEY (id_phim, id_dien_vien)
);

CREATE INDEX idx_phim_dienvien_phim ON phim_dien_vien (id_phim);

-- Bảng 11: Bảng hình ảnh
CREATE TABLE IF NOT EXISTS hinh_anh
(
    id_hinh_anh   SERIAL PRIMARY KEY,
    ten_hinh_anh  VARCHAR(100) NOT NULL,
    loai_hinh_anh VARCHAR(100) NOT NULL,
    url           VARCHAR(255),
    id_phim       INT REFERENCES phim (id_phim) ON DELETE CASCADE
);

-- Bảng 12: Bảng trailer
CREATE TABLE IF NOT EXISTS trailer
(
    id_trailer SERIAL PRIMARY KEY,
    url        TEXT NOT NULL,
    id_phim    INT  NOT NULL UNIQUE,
    CONSTRAINT fk_trailer_phim FOREIGN KEY (id_phim)
        REFERENCES phim (id_phim) ON DELETE CASCADE
);

-- Bảng 13: Bảng khách hàng
CREATE TABLE IF NOT EXISTS khach_hang
(
    id_khach_hang    SERIAL PRIMARY KEY,
    ten_khach_hang   VARCHAR(100) NOT NULL,
    email            VARCHAR(100) NOT NULL UNIQUE,
    so_dien_thoai    VARCHAR(15)  NOT NULL,
    ngay_sinh        DATE CHECK (ngay_sinh <= CURRENT_DATE),
    gioi_tinh        VARCHAR(10) CHECK (gioi_tinh IN ('Nam', 'Nu', 'Khac')),
    trang_thai       VARCHAR(20)           DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG', 'BI_CAM')),
    diem_tich_luy    INT                   DEFAULT 0 CHECK (diem_tich_luy >= 0),
    cccd             VARCHAR(12) UNIQUE,
    id_avatar        BIGINT,

    ngay_tao         DATE         NOT NULL DEFAULT CURRENT_DATE,
    hang_thanh_vien  VARCHAR(20)           DEFAULT 'Dong'
        CHECK (hang_thanh_vien IN ('Dong', 'Bac', 'Vang', 'Kim Cuong')),
    ghi_chu          TEXT,
    anh_dai_dien     VARCHAR(255),
    dia_chi          TEXT,
    ngay_cap_nhat    TIMESTAMP             DEFAULT CURRENT_TIMESTAMP,
    so_lan_mua_ve    INTEGER               DEFAULT 0,
    tong_tien_da_mua DECIMAL(15, 2)        DEFAULT 0.00
);

-- Hàm cập nhật hạng thành viên
CREATE OR REPLACE FUNCTION cap_nhat_hang_thanh_vien()
    RETURNS TRIGGER AS
$$
BEGIN
    -- Hệ thống phân loại khách hàng mới
    IF NEW.diem_tich_luy >= 1000 THEN
        NEW.hang_thanh_vien := 'KIM_CUONG';
    ELSIF NEW.diem_tich_luy >= 500 THEN
        NEW.hang_thanh_vien := 'VANG';
    ELSIF NEW.diem_tich_luy >= 100 THEN
        NEW.hang_thanh_vien := 'BAC';
    ELSE
        NEW.hang_thanh_vien := 'DONG';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger khi INSERT hoặc UPDATE diem_tich_luy
CREATE TRIGGER trg_cap_nhat_hang_thanh_vien
    BEFORE INSERT OR UPDATE OF diem_tich_luy
    ON khach_hang
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_hang_thanh_vien();

CREATE INDEX idx_khach_hang_email ON khach_hang (email);

-- Bảng 14: Bảng avatars
CREATE TABLE IF NOT EXISTS avatars (
    id BIGSERIAL PRIMARY KEY,
    ten_avatar VARCHAR(100) NOT NULL,
    url_avatar VARCHAR(500) NOT NULL,
    mo_ta TEXT,
    trang_thai BOOLEAN NOT NULL DEFAULT TRUE,
    ngay_tao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE avatars IS 'Bảng quản lý avatar cho khách hàng';
COMMENT ON COLUMN avatars.ten_avatar IS 'Tên avatar';
COMMENT ON COLUMN avatars.url_avatar IS 'URL hình ảnh avatar';
COMMENT ON COLUMN avatars.mo_ta IS 'Mô tả avatar';
COMMENT ON COLUMN avatars.trang_thai IS 'Trạng thái hoạt động của avatar';

-- Index cho bảng avatars
CREATE INDEX IF NOT EXISTS idx_avatars_trang_thai ON avatars(trang_thai);

-- Bảng 15: Bảng nhân viên
CREATE TABLE IF NOT EXISTS nhan_vien
(
    id_nhan_vien          SERIAL PRIMARY KEY,
    ten_nhan_vien         VARCHAR(100)        NOT NULL,
    email                 VARCHAR(100) UNIQUE NOT NULL,
    so_dien_thoai         VARCHAR(15)         NOT NULL,
    ngay_sinh             DATE CHECK (ngay_sinh <= CURRENT_DATE),
    gioi_tinh             VARCHAR(10) CHECK (gioi_tinh IN ('Nam', 'Nu', 'Khac')),
    cccd                  VARCHAR(20) UNIQUE,
    trang_thai            VARCHAR(20)    DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG')),
    ngay_vao_lam          DATE                NOT NULL CHECK (ngay_vao_lam <= CURRENT_DATE),
    chuc_vu               VARCHAR(50)         NOT NULL
        CHECK (chuc_vu IN ('THU_NGAN', 'SOAT_VE', 'BAN_BAP_NUOC', 'ONLINE_SUPPORT')),
    luong_co_ban          NUMERIC(15, 2) CHECK (luong_co_ban >= 0),
    loai_hop_dong         VARCHAR(50) CHECK (loai_hop_dong IN ('CHINH_THUC')),
    ngay_cap_nhat         TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    ghi_chu               TEXT,
    id_rap_chieu          INT                 NOT NULL REFERENCES rap_chieu (id_rap_chieu) ON DELETE CASCADE,
    anh_dai_dien          VARCHAR(255),
    dia_chi               TEXT,
    so_lan_ban_ve         INTEGER        DEFAULT 0,
    tong_doanh_thu_ban_ve DECIMAL(15, 2) DEFAULT 0.00
);

-- Bảng 16: Bảng tài khoản người dùng
CREATE TABLE IF NOT EXISTS tai_khoan_nguoi_dung
(
    id_user_account    SERIAL PRIMARY KEY,
    ten_dang_nhap      VARCHAR(100)                     NOT NULL UNIQUE,
    mat_khau           VARCHAR(255)                     NOT NULL,
    email              VARCHAR(100),
    lan_dang_nhap_cuoi TIMESTAMP,
    id_vai_tro         INT REFERENCES vai_tro (id_role) NOT NULL,
    id_khach_hang      INT REFERENCES khach_hang (id_khach_hang) ON DELETE CASCADE,
    id_nhan_vien       INT REFERENCES nhan_vien (id_nhan_vien) ON DELETE CASCADE,
    trang_thai         VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG')),
    CONSTRAINT only_one_fk CHECK (
        (id_khach_hang IS NOT NULL AND id_nhan_vien IS NULL)
            OR (id_khach_hang IS NULL AND id_nhan_vien IS NOT NULL)
        )
);

-- Cập nhật bảng tai_khoan_nguoi_dung để hỗ trợ social login
ALTER TABLE tai_khoan_nguoi_dung 
ADD COLUMN IF NOT EXISTS social_id VARCHAR(100),
ADD COLUMN IF NOT EXISTS social_provider VARCHAR(20) CHECK (social_provider IN ('GOOGLE', 'FACEBOOK')),
ADD COLUMN IF NOT EXISTS avatar_url VARCHAR(500),
ADD COLUMN IF NOT EXISTS email_verified BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS social_verified BOOLEAN DEFAULT false;

-- Tạo index cho social login
CREATE INDEX IF NOT EXISTS idx_tai_khoan_social_id ON tai_khoan_nguoi_dung (social_id, social_provider);

-- Bảng 17: Bảng tài khoản xã hội
CREATE TABLE IF NOT EXISTS tai_khoan_xa_hoi (
    id_tai_khoan_xa_hoi SERIAL PRIMARY KEY,
    id_nguoi_dung INT NOT NULL REFERENCES tai_khoan_nguoi_dung (id_user_account) ON DELETE CASCADE,
    nha_cung_cap VARCHAR(20) NOT NULL CHECK (nha_cung_cap IN ('GOOGLE', 'FACEBOOK')),
    id_nguoi_dung_nha_cung_cap VARCHAR(100) NOT NULL,
    email_nguoi_dung_nha_cung_cap VARCHAR(255),
    ten_nguoi_dung_nha_cung_cap VARCHAR(255),
    anh_dai_dien_nguoi_dung_nha_cung_cap VARCHAR(500),
    ma_truy_cap TEXT,
    ma_lay_lai TEXT,
    thoi_gian_het_han_ma TIMESTAMP,
    ngay_tao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    trang_thai_hoat_dong BOOLEAN NOT NULL DEFAULT true,
    UNIQUE(nha_cung_cap, id_nguoi_dung_nha_cung_cap)
);

-- Index cho tai_khoan_xa_hoi
CREATE INDEX IF NOT EXISTS idx_tai_khoan_xa_hoi_nguoi_dung ON tai_khoan_xa_hoi (id_nguoi_dung);
CREATE INDEX IF NOT EXISTS idx_tai_khoan_xa_hoi_nha_cung_cap ON tai_khoan_xa_hoi (nha_cung_cap);
CREATE INDEX IF NOT EXISTS idx_tai_khoan_xa_hoi_id_nguoi_dung_nha_cung_cap ON tai_khoan_xa_hoi (id_nguoi_dung_nha_cung_cap);

-- Trigger để cập nhật updated_at
CREATE OR REPLACE FUNCTION cap_nhat_ngay_cap_nhat_tai_khoan_xa_hoi()
RETURNS TRIGGER AS $$
BEGIN
    NEW.ngay_cap_nhat = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cap_nhat_ngay_cap_nhat_tai_khoan_xa_hoi
    BEFORE UPDATE ON tai_khoan_xa_hoi
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat_tai_khoan_xa_hoi();

-- Bảng 18: Bảng voucher
CREATE TABLE IF NOT EXISTS voucher
(
    id_voucher      SERIAL PRIMARY KEY,
    ten_voucher     VARCHAR(100) NOT NULL UNIQUE,
    phan_tram_giam  DECIMAL(5, 2) CHECK (phan_tram_giam >= 0 AND phan_tram_giam <= 100),
    muc_giam_toi_da DECIMAL(15, 2) CHECK (muc_giam_toi_da >= 0),
    so_tien_giam    DECIMAL(15, 2) CHECK (so_tien_giam >= 0),
    ngay_bat_dau    DATE         NOT NULL,
    ngay_ket_thuc   DATE         NOT NULL,
    trang_thai      VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG', 'HET_HAN', 'DA_SU_DUNG')),
    so_luong        INT          NOT NULL CHECK (so_luong >= 0),
    dieu_kien_giam  TEXT,
    ngay_tao        DATE         NOT NULL CHECK (ngay_tao <= CURRENT_DATE),
    CONSTRAINT valid_ngay CHECK (ngay_bat_dau <= ngay_ket_thuc),
    CONSTRAINT at_least_one_discount CHECK (phan_tram_giam IS NOT NULL OR so_tien_giam IS NOT NULL)
);

-- Trigger: Tự động cập nhật trạng thái Voucher khi hết hạn
CREATE OR REPLACE FUNCTION cap_nhat_trang_thai_voucher()
    RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.ngay_ket_thuc < CURRENT_DATE THEN
        NEW.trang_thai := 'HET_HAN';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_voucher_het_han
    AFTER INSERT OR UPDATE
    ON Voucher
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_trang_thai_voucher();


-- Bảng 19: Bảng khách hàng voucher
CREATE TABLE IF NOT EXISTS khach_hang_voucher
(
    id_khach_hang INT REFERENCES khach_hang (id_khach_hang) ON DELETE CASCADE,
    id_voucher    INT REFERENCES voucher (id_voucher) ON DELETE CASCADE,
    ngay_nhan     DATE DEFAULT CURRENT_DATE,
    trang_thai VARCHAR(50) DEFAULT 'CHUA_SU_DUNG',
    PRIMARY KEY (id_khach_hang, id_voucher)
);

-- Bảng 20: Bảng hóa đơn
CREATE TABLE IF NOT EXISTS hoa_don
(
    id_hoa_don             SERIAL PRIMARY KEY,
    ten_hoa_don            VARCHAR(100)   NOT NULL,
    tong_tien              DECIMAL(15, 2) NOT NULL CHECK (tong_tien >= 0),
    tien_giam              DECIMAL(15, 2) CHECK (tien_giam >= 0),
    ngay_dat               DATE           NOT NULL CHECK (ngay_dat <= CURRENT_DATE),
    loai_hoa_don           VARCHAR(50)    NOT NULL CHECK (loai_hoa_don IN ('Online', 'Tai_Quay')),
    so_dien_thoai          VARCHAR(15)    NOT NULL,
    ten_khach_hang         VARCHAR(100)   NOT NULL,
    trang_thai             VARCHAR(20) DEFAULT 'CHO_THANH_TOAN'
        CHECK (trang_thai IN ('CHO_THANH_TOAN', 'DA_THANH_TOAN', 'DA_HUY')),
    id_khach_hang          INT REFERENCES khach_hang (id_khach_hang) ON DELETE SET NULL,
    id_nhan_vien           INT REFERENCES nhan_vien (id_nhan_vien) ON DELETE SET NULL,
    id_voucher             INT REFERENCES voucher (id_voucher) ON DELETE SET NULL,
    -- Constraint logic sẽ được sửa ở dưới
    -- ma_giao_dich_vnpay đã được thay thế bằng ma_giao_dich ở dưới
    ngay_tao               TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    ghi_chu                TEXT,
    phuong_thuc_thanh_toan VARCHAR(50),
    trang_thai_thanh_toan  VARCHAR(20) DEFAULT 'CHO_THANH_TOAN'
);

-- Bảng 21: Bảng thanh toán
CREATE TABLE IF NOT EXISTS thanh_toan
(
    id_thanh_toan          SERIAL PRIMARY KEY,
    id_hoa_don             INT            NOT NULL REFERENCES hoa_don (id_hoa_don) ON DELETE CASCADE,
    phuong_thuc_thanh_toan VARCHAR(50)    NOT NULL,
    ngay_thanh_toan        DATE           NOT NULL CHECK (ngay_thanh_toan <= CURRENT_DATE),
    so_tien                DECIMAL(15, 2) NOT NULL CHECK (so_tien >= 0),
    trang_thai             VARCHAR(20) DEFAULT 'CHO_XU_LY'
        CHECK (trang_thai IN ('CHO_XU_LY', 'HOAN_THANH', 'DA_HUY'))
);


-- Bảng 22: Bảng ghế ngồi
CREATE TABLE IF NOT EXISTS ghe_ngoi
(
    id_ghe_ngoi    SERIAL PRIMARY KEY,
    hang_ghe       VARCHAR(10)    NOT NULL,  -- A, B, C, D, ...
    so_ghe         VARCHAR(10)    NOT NULL,  -- 1, 2, 3, 4, ...
    id_phong_chieu INT            NOT NULL REFERENCES phong_chieu (id_phong_chieu) ON DELETE CASCADE,
    trang_thai     VARCHAR(20)    DEFAULT 'CON_TRONG'
        CHECK (trang_thai IN ('CON_TRONG', 'DA_DAT', 'DANG_SU_DUNG', 'DANG_GIU')),
    loai_ghe       VARCHAR(50)    NOT NULL CHECK (loai_ghe IN ('Thuong', 'VIP', 'GheDoi')),
    gia_ghe_co_ban DECIMAL(10, 2) NOT NULL DEFAULT 50000.00,  -- Giá cơ bản của ghế
    hold_time      TIMESTAMP,     -- Thời gian giữ ghế
    hold_user_id   INT,           -- ID người dùng đang giữ ghế
    ngay_tao       TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat  TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_ghe_phong UNIQUE (id_phong_chieu, hang_ghe, so_ghe)
);

-- Comments để giải thích
COMMENT ON TABLE ghe_ngoi IS 'Bảng quản lý ghế ngồi theo layout Excel-like (A1, A2, B1, B2...)';
COMMENT ON COLUMN ghe_ngoi.hang_ghe IS 'Hàng ghế (A, B, C, D...) - tương ứng với hàng trong Excel';
COMMENT ON COLUMN ghe_ngoi.so_ghe IS 'Số ghế (1, 2, 3, 4...) - tương ứng với cột trong Excel';
COMMENT ON COLUMN ghe_ngoi.gia_ghe_co_ban IS 'Giá cơ bản của ghế (VNĐ) - có thể thay đổi theo suất chiếu';
COMMENT ON COLUMN ghe_ngoi.hold_time IS 'Thời gian bắt đầu giữ ghế';
COMMENT ON COLUMN ghe_ngoi.hold_user_id IS 'ID người dùng đang giữ ghế';

-- Bảng 23: Bảng giá vé suất chiếu
CREATE TABLE IF NOT EXISTS gia_ve_suat_chieu
(
    id_gia_ve      SERIAL PRIMARY KEY,
    id_suat_chieu  INT            NOT NULL REFERENCES suat_chieu (id_suat_chieu) ON DELETE CASCADE,
    loai_ghe       VARCHAR(50)    NOT NULL CHECK (loai_ghe IN ('Thuong', 'VIP', 'GheDoi')),
    gia_ve         DECIMAL(10, 2) NOT NULL CHECK (gia_ve > 0),
    phan_tram_giam DECIMAL(5, 2)  DEFAULT 0.00 CHECK (phan_tram_giam >= 0 AND phan_tram_giam <= 100),
    gia_sau_giam   DECIMAL(10, 2) GENERATED ALWAYS AS (gia_ve * (1 - phan_tram_giam/100)) STORED,
    ngay_tao       TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat  TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_gia_ve_suat_loai UNIQUE (id_suat_chieu, loai_ghe)
);

COMMENT ON TABLE gia_ve_suat_chieu IS 'Bảng quản lý giá vé linh hoạt theo từng suất chiếu';
COMMENT ON COLUMN gia_ve_suat_chieu.gia_ve IS 'Giá vé gốc (VNĐ)';
COMMENT ON COLUMN gia_ve_suat_chieu.phan_tram_giam IS 'Phần trăm giảm giá (0-100)';
COMMENT ON COLUMN gia_ve_suat_chieu.gia_sau_giam IS 'Giá vé sau khi giảm (tự động tính)';

-- Index cho bảng giá vé
CREATE INDEX IF NOT EXISTS idx_gia_ve_suat_chieu ON gia_ve_suat_chieu(id_suat_chieu);
CREATE INDEX IF NOT EXISTS idx_gia_ve_loai_ghe ON gia_ve_suat_chieu(loai_ghe);

-- Index để tối ưu truy vấn
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_phong ON ghe_ngoi(id_phong_chieu);
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_trang_thai ON ghe_ngoi(trang_thai);
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_loai ON ghe_ngoi(loai_ghe);
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_hold_user ON ghe_ngoi(hold_user_id);

-- View: Hiển thị layout ghế theo phòng chiếu
CREATE OR REPLACE VIEW v_layout_ghe_phong AS
SELECT
    id_phong_chieu,
    hang_ghe,
    string_agg(
        CASE
            WHEN trang_thai = 'CON_TRONG' THEN so_ghe || '(' || loai_ghe || ')'
            WHEN trang_thai = 'DA_DAT' THEN so_ghe || '[ĐÃ ĐẶT]'
            WHEN trang_thai = 'DANG_GIU' THEN so_ghe || '[ĐANG GIỮ]'
            ELSE so_ghe || '[ĐANG SỬ DỤNG]'
        END,
        ' ' ORDER BY so_ghe::integer
    ) as layout_hang
FROM ghe_ngoi
GROUP BY id_phong_chieu, hang_ghe
ORDER BY id_phong_chieu, hang_ghe;

-- Function: Tự động giải phóng ghế đã giữ quá lâu (15 phút)
CREATE OR REPLACE FUNCTION giai_phong_ghe_het_han()
RETURNS INTEGER AS $$
DECLARE
    so_ghe_da_giai_phong INTEGER := 0;
BEGIN
    UPDATE ghe_ngoi
    SET trang_thai = 'CON_TRONG',
        hold_time = NULL,
        hold_user_id = NULL,
        ngay_cap_nhat = CURRENT_TIMESTAMP
    WHERE trang_thai = 'DANG_GIU'
      AND hold_time < CURRENT_TIMESTAMP - INTERVAL '15 minutes';
    
    GET DIAGNOSTICS so_ghe_da_giai_phong = ROW_COUNT;
    RETURN so_ghe_da_giai_phong;
END;
$$ LANGUAGE plpgsql;

-- Function: Tính giá vé động cho ghế theo suất chiếu
CREATE OR REPLACE FUNCTION tinh_gia_ve_ghe(
    p_id_ghe_ngoi INT,
    p_id_suat_chieu INT
)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    gia_ve_tinh DECIMAL(10,2) := 0;
    loai_ghe_ngoi VARCHAR(50);
BEGIN
    -- Lấy loại ghế
    SELECT loai_ghe INTO loai_ghe_ngoi
    FROM ghe_ngoi
    WHERE id_ghe_ngoi = p_id_ghe_ngoi;
    
    -- Lấy giá vé từ bảng gia_ve_suat_chieu
    SELECT gia_sau_giam INTO gia_ve_tinh
    FROM gia_ve_suat_chieu
    WHERE id_suat_chieu = p_id_suat_chieu
      AND loai_ghe = loai_ghe_ngoi;
    
    -- Nếu không có giá riêng, dùng giá cơ bản
    IF gia_ve_tinh IS NULL OR gia_ve_tinh = 0 THEN
        SELECT gia_ghe_co_ban INTO gia_ve_tinh
        FROM ghe_ngoi
        WHERE id_ghe_ngoi = p_id_ghe_ngoi;
    END IF;
    
    RETURN COALESCE(gia_ve_tinh, 50000.00);
END;
$$ LANGUAGE plpgsql;

-- Function: Áp dụng giá vé mặc định cho suất chiếu mới
CREATE OR REPLACE FUNCTION ap_dung_gia_ve_mac_dinh(p_id_suat_chieu INT)
RETURNS VOID AS $$
BEGIN
    -- Áp dụng giá vé mặc định cho các loại ghế
    INSERT INTO gia_ve_suat_chieu (id_suat_chieu, loai_ghe, gia_ve, phan_tram_giam)
    VALUES 
        (p_id_suat_chieu, 'Thuong', 50000.00, 0.00),
        (p_id_suat_chieu, 'VIP', 80000.00, 0.00),
        (p_id_suat_chieu, 'GheDoi', 100000.00, 0.00)
    ON CONFLICT (id_suat_chieu, loai_ghe) DO NOTHING;
END;
$$ LANGUAGE plpgsql;

-- Bảng 24: Bảng suất chiếu
CREATE TABLE IF NOT EXISTS suat_chieu
(
    id_suat_chieu      SERIAL PRIMARY KEY,
    ten_suat_chieu     VARCHAR(100)   NOT NULL,
    ngay_chieu         DATE           NOT NULL,
    -- gio_chieu đã được gộp vào thoi_gian_bat_dau
    thoi_gian_bat_dau  TIME           NOT NULL,
    thoi_gian_ket_thuc TIME           NOT NULL,
    trang_thai         VARCHAR(20)    DEFAULT 'DA_LEN_LICH'
        CHECK (trang_thai IN ('DA_LEN_LICH', 'DANG_CHIEU', 'HOAN_THANH', 'DA_HUY')),
    id_phim            INT            NOT NULL REFERENCES phim (id_phim) ON DELETE CASCADE,
    id_phong_chieu     INT            NOT NULL REFERENCES phong_chieu (id_phong_chieu) ON DELETE CASCADE,
    CONSTRAINT valid_thoi_gian CHECK (thoi_gian_bat_dau < thoi_gian_ket_thuc),
    CONSTRAINT suat_chieu_thoi_gian_hop_ly CHECK (
        thoi_gian_ket_thuc > thoi_gian_bat_dau
    ),
    so_ghe_con_trong   INTEGER        NOT NULL DEFAULT 0,
    tong_so_ghe        INTEGER        NOT NULL DEFAULT 0,
    ngay_tao           TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat      TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    ghi_chu            TEXT
);

-- Trigger: Tự động tạo giá vé mặc định khi tạo suất chiếu mới
CREATE OR REPLACE FUNCTION trigger_tao_gia_ve_mac_dinh()
RETURNS TRIGGER AS $$
BEGIN
    -- Tự động tạo giá vé mặc định cho suất chiếu mới
    PERFORM ap_dung_gia_ve_mac_dinh(NEW.id_suat_chieu);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER IF NOT EXISTS trg_tao_gia_ve_mac_dinh
    AFTER INSERT ON suat_chieu
    FOR EACH ROW
EXECUTE FUNCTION trigger_tao_gia_ve_mac_dinh();

CREATE INDEX idx_suat_chieu_ngay ON suat_chieu (ngay_chieu);


-- Bảng 25: Bảng vé phim
CREATE TABLE IF NOT EXISTS ve_phim
(
    id_ve_phim            SERIAL PRIMARY KEY,
    gia_ve                DECIMAL(15, 2) NOT NULL CHECK (gia_ve >= 0),
    ngay_dat              DATE           NOT NULL CHECK (ngay_dat <= CURRENT_DATE),
    id_suat_chieu         INT            NOT NULL REFERENCES suat_chieu (id_suat_chieu) ON DELETE CASCADE,
    id_khach_hang         INT            NOT NULL REFERENCES khach_hang (id_khach_hang),
    id_ghe_ngoi           INT            NOT NULL REFERENCES ghe_ngoi (id_ghe_ngoi) ON DELETE CASCADE,
    id_hoa_don            INT            NOT NULL REFERENCES hoa_don (id_hoa_don) ON DELETE CASCADE,
    id_phim               INT            NOT NULL REFERENCES phim (id_phim) ON DELETE CASCADE,
    id_nhan_vien          INT            REFERENCES nhan_vien (id_nhan_vien), -- NULL cho vé online
    id_phong_chieu        INT            NOT NULL REFERENCES phong_chieu (id_phong_chieu) ON DELETE CASCADE,
    trang_thai            VARCHAR(20) DEFAULT 'CON_TRONG'
        CHECK (trang_thai IN ('CON_TRONG', 'DA_BAN', 'DA_DAT')),
    ma_ve                 VARCHAR(50) UNIQUE,
    ngay_tao              TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat         TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    ghi_chu               TEXT,
    trang_thai_thanh_toan VARCHAR(20) DEFAULT 'CHO_THANH_TOAN',
    CONSTRAINT ve_phim_trang_thai_logic CHECK (
        (trang_thai = 'DA_DAT' AND ma_ve IS NOT NULL) OR
        (trang_thai = 'DA_BAN' AND ma_ve IS NOT NULL) OR
        (trang_thai = 'CON_TRONG')
    ),
    CONSTRAINT ve_phim_gia_hop_ly CHECK (gia_ve >= 10000 AND gia_ve <= 1000000)
);

CREATE INDEX idx_vephim_id_hoa_don ON ve_phim (id_hoa_don);


-- Trigger: Tự động cập nhật trạng thái VePhim thành da_ban sau khi thanh toán
CREATE OR REPLACE FUNCTION cap_nhat_trang_thai_ve_sau_thanh_toan()
    RETURNS TRIGGER AS
$$
BEGIN
    IF NEW.trang_thai = 'HOAN_THANH' THEN
        UPDATE ve_phim
        SET trang_thai = 'DA_BAN'
        WHERE id_hoa_don = NEW.id_hoa_don;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cap_nhat_ve
    AFTER UPDATE
    ON thanh_toan
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_trang_thai_ve_sau_thanh_toan();

-- View: Danh sách hóa đơn đã thanh toán kèm khách hàng
CREATE OR REPLACE VIEW v_danh_sach_hoa_don_thanh_toan AS
SELECT h.id_hoa_don,
       h.ten_hoa_don,
       h.tong_tien,
       h.tien_giam,
       h.ngay_dat,
       k.ten_khach_hang,
       h.trang_thai
FROM hoa_don h
         JOIN khach_hang k ON h.id_khach_hang = k.id_khach_hang
WHERE h.trang_thai = 'DA_THANH_TOAN';


-- View: Lịch chiếu hôm nay
CREATE VIEW v_lich_chieu_hom_nay AS
SELECT s.id_suat_chieu,
       s.ten_suat_chieu,
       p.ten_phim,
       s.ngay_chieu,
       s.thoi_gian_bat_dau,
       pc.ten_phong_chieu,
       r.ten_rap_chieu
FROM suat_chieu s
         JOIN phim p ON s.id_phim = p.id_phim
         JOIN phong_chieu pc ON s.id_phong_chieu = pc.id_phong_chieu
         JOIN rap_chieu r ON pc.id_rap_chieu = r.id_rap_chieu
WHERE s.ngay_chieu = CURRENT_DATE;

-- Bảng 26: Bảng combo ăn uống
CREATE TABLE IF NOT EXISTS combo_an_uong
(
    id_combo      SERIAL PRIMARY KEY,
    ten_combo     VARCHAR(100)   NOT NULL,
    mo_ta         TEXT,
    gia_combo     DECIMAL(10, 2) NOT NULL CHECK (gia_combo > 0),
    trang_thai    VARCHAR(20) DEFAULT 'HOAT_DONG' CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG')),
    ngay_tao      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 27: Bảng đánh giá phim
CREATE TABLE IF NOT EXISTS danh_gia_phim (
                               id_danh_gia SERIAL PRIMARY KEY,
                               id_phim INT NOT NULL REFERENCES phim (id_phim) ON DELETE CASCADE,
                               id_khach_hang INT NOT NULL REFERENCES khach_hang (id_khach_hang) ON DELETE CASCADE,
                               so_sao INTEGER NOT NULL CHECK (so_sao >= 1 AND so_sao <= 5),
                               noi_dung_danh_gia TEXT,
                               ngay_danh_gia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                               trang_thai VARCHAR(20) DEFAULT 'HOAT_DONG',
                               tieu_de_danh_gia VARCHAR(100),
                               co_anh_kem_theo BOOLEAN DEFAULT FALSE,
                               so_luot_thich INTEGER DEFAULT 0,
                               so_luot_phan_hoi INTEGER DEFAULT 0,
                               da_xem_phim BOOLEAN DEFAULT FALSE,
                               ngay_xem_phim TIMESTAMP,
                               rap_chieu VARCHAR(100),
                               loai_ve VARCHAR(20),
                               gia_ve DECIMAL(10, 2),
                               UNIQUE (id_phim, id_khach_hang)
);

-- Bảng 28: Bảng hóa đơn combo
CREATE TABLE IF NOT EXISTS hoa_don_combo
(
    id_hoa_don INT            NOT NULL REFERENCES hoa_don (id_hoa_don) ON DELETE CASCADE,
    id_combo   INT            NOT NULL REFERENCES combo_an_uong (id_combo) ON DELETE CASCADE,
    so_luong   INTEGER        NOT NULL DEFAULT 1 CHECK (so_luong > 0),
    gia_combo  DECIMAL(10, 2) NOT NULL CHECK (gia_combo > 0),
    PRIMARY KEY (id_hoa_don, id_combo)
);


--TẠO CÁC INDEX ĐỂ TỐI ƯU HIỆU SUẤT
-- =====================================================
-- Index cho bảng phim
CREATE INDEX IF NOT EXISTS idx_phim_trang_thai ON phim (trang_thai);
CREATE INDEX IF NOT EXISTS idx_phim_ngay_phat_hanh ON phim (ngay_phat_hanh);
CREATE INDEX IF NOT EXISTS idx_phim_tuoi_gioi_han ON phim (tuoi_gioi_han);
CREATE INDEX IF NOT EXISTS idx_phim_nam_san_xuat ON phim (nam_san_xuat);

-- Index cho bảng suat_chieu
CREATE INDEX IF NOT EXISTS idx_suat_chieu_ngay_gio ON suat_chieu (ngay_chieu, thoi_gian_bat_dau);
CREATE INDEX IF NOT EXISTS idx_suat_chieu_trang_thai ON suat_chieu (trang_thai);
CREATE INDEX IF NOT EXISTS idx_suat_chieu_phim ON suat_chieu (id_phim);

-- Index cho bảng ghe_ngoi
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_phong_trang_thai ON ghe_ngoi (id_phong_chieu, trang_thai);
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_loai_gia ON ghe_ngoi (loai_ghe, gia_ghe_co_ban);

-- Index cho bảng hoa_don
CREATE INDEX IF NOT EXISTS idx_hoa_don_ngay_dat ON hoa_don (ngay_dat);
CREATE INDEX IF NOT EXISTS idx_hoa_don_trang_thai ON hoa_don (trang_thai);
CREATE INDEX IF NOT EXISTS idx_hoa_don_khach_hang ON hoa_don (id_khach_hang);

-- Index cho bảng ve_phim
CREATE INDEX IF NOT EXISTS idx_ve_phim_suat_chieu ON ve_phim (id_suat_chieu);
CREATE INDEX IF NOT EXISTS idx_ve_phim_trang_thai ON ve_phim (trang_thai);
CREATE INDEX IF NOT EXISTS idx_ve_phim_ma_ve ON ve_phim (ma_ve);

-- Index cho bảng khach_hang
CREATE INDEX IF NOT EXISTS idx_khach_hang_hang_thanh_vien ON khach_hang (hang_thanh_vien);
CREATE INDEX IF NOT EXISTS idx_khach_hang_diem_tich_luy ON khach_hang (diem_tich_luy);

-- Index cho bảng nhan_vien
CREATE INDEX IF NOT EXISTS idx_nhan_vien_chuc_vu ON nhan_vien (chuc_vu);
CREATE INDEX IF NOT EXISTS idx_nhan_vien_rap_chieu ON nhan_vien (id_rap_chieu);

-- Index cho bảng danh_gia_phim
CREATE INDEX IF NOT EXISTS idx_danh_gia_phim_diem ON danh_gia_phim (so_sao);
CREATE INDEX IF NOT EXISTS idx_danh_gia_phim_ngay ON danh_gia_phim (ngay_danh_gia);


--TẠO CÁC TRIGGER VÀ FUNCTION
-- =====================================================

-- Function tự động cập nhật ngay_cap_nhat
CREATE OR REPLACE FUNCTION cap_nhat_ngay_cap_nhat()
    RETURNS TRIGGER AS
$$
BEGIN
    NEW.ngay_cap_nhat = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger cho các bảng có ngay_cap_nhat
CREATE TRIGGER trg_cap_nhat_ngay_phim
    BEFORE UPDATE
    ON phim
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_suat_chieu
    BEFORE UPDATE
    ON suat_chieu
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_ghe_ngoi
    BEFORE UPDATE
    ON ghe_ngoi
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_hoa_don
    BEFORE UPDATE
    ON hoa_don
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_ve_phim
    BEFORE UPDATE
    ON ve_phim
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_khach_hang
    BEFORE UPDATE
    ON khach_hang
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_nhan_vien
    BEFORE UPDATE
    ON nhan_vien
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_rap_chieu
    BEFORE UPDATE
    ON rap_chieu
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

-- Triggers cho hệ thống khuyến mãi
CREATE TRIGGER trg_cap_nhat_ngay_chien_dich
    BEFORE UPDATE
    ON chien_dich_khuyen_mai
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

CREATE TRIGGER trg_cap_nhat_ngay_khuyen_mai
    BEFORE UPDATE
    ON khuyen_mai
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

-- Trigger tự động cập nhật trạng thái chiến dịch
CREATE OR REPLACE FUNCTION cap_nhat_trang_thai_chien_dich()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.ngay_ket_thuc < CURRENT_DATE THEN
        NEW.trang_thai := 'HET_HAN';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cap_nhat_trang_thai_chien_dich
    BEFORE INSERT OR UPDATE ON chien_dich_khuyen_mai
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_trang_thai_chien_dich();

-- Trigger tự động cập nhật số lượng đã sử dụng
CREATE OR REPLACE FUNCTION cap_nhat_so_luong_su_dung()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE khuyen_mai 
    SET so_luong_da_su_dung = so_luong_da_su_dung + 1
    WHERE id_khuyen_mai = NEW.id_khuyen_mai;
    
    -- Kiểm tra nếu đã hết số lượng
    UPDATE khuyen_mai 
    SET trang_thai = 'HET_HAN'
    WHERE id_khuyen_mai = NEW.id_khuyen_mai 
    AND so_luong_toi_da > 0 
    AND so_luong_da_su_dung >= so_luong_toi_da;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cap_nhat_so_luong_su_dung
    AFTER INSERT ON lich_su_khuyen_mai
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_so_luong_su_dung();

-- Triggers cho hệ thống review nâng cao
CREATE TRIGGER trg_cap_nhat_ngay_ai_summaries
    BEFORE UPDATE
    ON ai_summaries
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

-- Triggers cho hệ thống điểm thưởng
CREATE TRIGGER trg_cap_nhat_ngay_quy_tac_diem_thuong
    BEFORE UPDATE
    ON quy_tac_diem_thuong
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_ngay_cap_nhat();

-- Function tự động tính điểm thưởng khi viết review
CREATE OR REPLACE FUNCTION tinh_diem_thuong_review()
    RETURNS TRIGGER AS
$$
DECLARE
    diem_review INTEGER := 10; -- Điểm cơ bản cho review
    diem_video INTEGER := 20;  -- Điểm thêm cho review có video
    diem_thuong INTEGER := 0;
BEGIN
    -- Tính điểm cơ bản
    diem_thuong := diem_review;
    
    -- Thêm điểm nếu có video
    IF NEW.co_video = TRUE THEN
        diem_thuong := diem_thuong + diem_video;
    END IF;
    
    -- Ghi lịch sử điểm thưởng
    INSERT INTO lich_su_diem_thuong (id_khach_hang, loai_hanh_dong, so_diem, mo_ta, id_tham_chieu)
    VALUES (NEW.id_khach_hang, 'VIET_REVIEW', diem_thuong, 
            CASE 
                WHEN NEW.co_video = TRUE THEN 'Viết review có video'
                ELSE 'Viết review'
            END, 
            NEW.id_danh_gia);
    
    -- Cập nhật điểm tích lũy cho khách hàng
    UPDATE khach_hang 
    SET diem_tich_luy = diem_tich_luy + diem_thuong
    WHERE id_khach_hang = NEW.id_khach_hang;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger tự động tính điểm khi viết review
CREATE TRIGGER trg_tinh_diem_thuong_review
    AFTER INSERT ON danh_gia_phim
    FOR EACH ROW
EXECUTE FUNCTION tinh_diem_thuong_review();

-- Triggers cho hệ thống chat
-- Function tự động cập nhật thời gian tin nhắn cuối
CREATE OR REPLACE FUNCTION cap_nhat_thoi_gian_tin_nhan_cuoi()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE phong_chat 
    SET thoi_gian_tin_nhan_cuoi = NEW.thoi_gian_tao 
    WHERE ma_phong_chat = NEW.ma_phong_chat;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cap_nhat_thoi_gian_tin_nhan_cuoi
    AFTER INSERT ON tin_nhan_chat
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_thoi_gian_tin_nhan_cuoi();

-- Functions cho hệ thống chat
-- Function: Tạo phòng chat mới
CREATE OR REPLACE FUNCTION tao_phong_chat_moi(
    p_id_khach_hang INT,
    p_ten_phong_chat VARCHAR(200) DEFAULT NULL,
    p_nhan_dan TEXT DEFAULT NULL
) RETURNS VARCHAR(50) AS $$
DECLARE
    v_ma_phong_chat VARCHAR(50);
    v_ten_khach_hang VARCHAR(100);
BEGIN
    -- Lấy tên khách hàng
    SELECT ten_khach_hang INTO v_ten_khach_hang
    FROM khach_hang
    WHERE id_khach_hang = p_id_khach_hang;
    
    IF v_ten_khach_hang IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy khách hàng với ID: %', p_id_khach_hang;
    END IF;
    
    -- Tạo ma_phong_chat
    v_ma_phong_chat := 'PHONG_' || UPPER(SUBSTRING(gen_random_uuid()::text, 1, 8));
    
    -- Tạo phòng chat
    INSERT INTO phong_chat (ma_phong_chat, ten_phong_chat, id_khach_hang, nhan_dan)
    VALUES (
        v_ma_phong_chat,
        COALESCE(p_ten_phong_chat, 'Hỗ trợ khách hàng - ' || v_ten_khach_hang),
        p_id_khach_hang,
        p_nhan_dan
    );
    
    -- Gửi tin nhắn chào mừng
    INSERT INTO tin_nhan_chat (ma_phong_chat, ten_nguoi_gui, loai_nguoi_gui, noi_dung_tin_nhan, loai_tin_nhan, da_doc)
    VALUES (
        v_ma_phong_chat,
        'Hệ thống',
        'HE_THONG',
        'Chào mừng bạn đến với hệ thống hỗ trợ khách hàng! Chúng tôi sẽ phản hồi trong thời gian sớm nhất.',
        'HE_THONG',
        true
    );
    
    RETURN v_ma_phong_chat;
END;
$$ LANGUAGE plpgsql;

-- Function: Gán nhân viên cho phòng chat
CREATE OR REPLACE FUNCTION gan_nhan_vien_cho_phong_chat(
    p_ma_phong_chat VARCHAR(50),
    p_id_nhan_vien INT
) RETURNS BOOLEAN AS $$
DECLARE
    v_ten_nhan_vien VARCHAR(100);
BEGIN
    -- Kiểm tra phòng chat tồn tại
    IF NOT EXISTS (SELECT 1 FROM phong_chat WHERE ma_phong_chat = p_ma_phong_chat) THEN
        RAISE EXCEPTION 'Không tìm thấy phòng chat: %', p_ma_phong_chat;
    END IF;
    
    -- Lấy tên nhân viên
    SELECT ten_nhan_vien INTO v_ten_nhan_vien
    FROM nhan_vien
    WHERE id_nhan_vien = p_id_nhan_vien;
    
    IF v_ten_nhan_vien IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy nhân viên với ID: %', p_id_nhan_vien;
    END IF;
    
    -- Cập nhật nhân viên cho phòng chat
    UPDATE phong_chat
    SET id_nhan_vien = p_id_nhan_vien
    WHERE ma_phong_chat = p_ma_phong_chat;
    
    -- Gửi tin nhắn thông báo
    INSERT INTO tin_nhan_chat (ma_phong_chat, ten_nguoi_gui, loai_nguoi_gui, noi_dung_tin_nhan, loai_tin_nhan, da_doc)
    VALUES (
        p_ma_phong_chat,
        'Hệ thống',
        'HE_THONG',
        'Nhân viên ' || v_ten_nhan_vien || ' đã được phân công hỗ trợ bạn.',
        'HE_THONG',
        true
    );
    
    RETURN true;
END;
$$ LANGUAGE plpgsql;

-- Function: Đóng phòng chat
CREATE OR REPLACE FUNCTION dong_phong_chat(p_ma_phong_chat VARCHAR(50)) RETURNS BOOLEAN AS $$
BEGIN
    -- Kiểm tra phòng chat tồn tại
    IF NOT EXISTS (SELECT 1 FROM phong_chat WHERE ma_phong_chat = p_ma_phong_chat) THEN
        RAISE EXCEPTION 'Không tìm thấy phòng chat: %', p_ma_phong_chat;
    END IF;
    
    -- Cập nhật trạng thái phòng chat
    UPDATE phong_chat
    SET trang_thai = 'DONG', thoi_gian_dong = CURRENT_TIMESTAMP, dang_hoat_dong = false
    WHERE ma_phong_chat = p_ma_phong_chat;
    
    -- Gửi tin nhắn thông báo đóng phòng
    INSERT INTO tin_nhan_chat (ma_phong_chat, ten_nguoi_gui, loai_nguoi_gui, noi_dung_tin_nhan, loai_tin_nhan, da_doc)
    VALUES (
        p_ma_phong_chat,
        'Hệ thống',
        'HE_THONG',
        'Phòng chat đã được đóng. Cảm ơn bạn đã sử dụng dịch vụ hỗ trợ!',
        'HE_THONG',
        true
    );
    
    RETURN true;
END;
$$ LANGUAGE plpgsql;

-- Function tự động tạo mã vé
CREATE OR REPLACE FUNCTION tao_ma_ve()
    RETURNS TRIGGER AS
$$
BEGIN
    NEW.ma_ve := 'VE' || LPAD(NEW.id_ve_phim::TEXT, 8, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger cho bảng ve_phim
CREATE TRIGGER trg_tao_ma_ve
    BEFORE INSERT
    ON ve_phim
    FOR EACH ROW
EXECUTE FUNCTION tao_ma_ve();


-- Cập nhật dữ liệu mẫu cho bảng phim
UPDATE phim
SET tuoi_gioi_han = 'T13',
    nam_san_xuat  = 2025,
    do_pho_bien   = 'PHO_BIEN',
    gia_ve_co_ban = 50000.00
WHERE id_phim = 1;

UPDATE phim
SET tuoi_gioi_han = 'T16',
    nam_san_xuat  = 2025,
    do_pho_bien   = 'PHO_BIEN',
    gia_ve_co_ban = 60000.00
WHERE id_phim = 2;

UPDATE phim
SET tuoi_gioi_han = 'P',
    nam_san_xuat  = 2025,
    do_pho_bien   = 'PHO_BIEN',
    gia_ve_co_ban = 55000.00
WHERE id_phim = 3;

-- Cập nhật dữ liệu mẫu cho bảng suat_chieu
UPDATE suat_chieu
SET so_ghe_con_trong = 60,
    tong_so_ghe      = 80
WHERE id_suat_chieu = 1;

UPDATE suat_chieu
SET so_ghe_con_trong = 70,
    tong_so_ghe      = 100
WHERE id_suat_chieu = 2;

-- Cập nhật dữ liệu mẫu cho bảng ghe_ngoi
UPDATE ghe_ngoi
SET gia_ghe_co_ban = 50000.00
WHERE loai_ghe = 'Thuong';

UPDATE ghe_ngoi
SET gia_ghe_co_ban = 80000.00
WHERE loai_ghe = 'VIP';

UPDATE ghe_ngoi
SET gia_ghe_co_ban = 120000.00
WHERE loai_ghe = 'GheDoi';


-- TẠO CÁC VIEW HỮU ÍCH
-- =====================================================

-- View: Danh sách hóa đơn đã thanh toán kèm khách hàng
CREATE OR REPLACE VIEW v_danh_sach_hoa_don_thanh_toan AS
SELECT h.id_hoa_don,
       h.ten_hoa_don,
       h.tong_tien,
       h.tien_giam,
       h.ngay_dat,
       k.ten_khach_hang,
       h.trang_thai
FROM hoa_don h
         JOIN khach_hang k ON h.id_khach_hang = k.id_khach_hang
WHERE h.trang_thai = 'DA_THANH_TOAN';

-- View: Lịch chiếu hôm nay
CREATE OR REPLACE VIEW v_lich_chieu_hom_nay AS
SELECT s.id_suat_chieu,
       s.ten_suat_chieu,
       p.ten_phim,
       s.ngay_chieu,
       s.thoi_gian_bat_dau,
       pc.ten_phong_chieu,
       r.ten_rap_chieu
FROM suat_chieu s
         JOIN phim p ON s.id_phim = p.id_phim
         JOIN phong_chieu pc ON s.id_phong_chieu = pc.id_phong_chieu
         JOIN rap_chieu r ON pc.id_rap_chieu = r.id_rap_chieu
WHERE s.ngay_chieu = CURRENT_DATE;

-- View: Thống kê doanh thu theo ngày
CREATE OR REPLACE VIEW v_doanh_thu_theo_ngay AS
SELECT h.ngay_dat,
       COUNT(h.id_hoa_don)            as so_hoa_don,
       SUM(h.tong_tien)               as tong_doanh_thu,
       SUM(h.tien_giam)               as tong_tien_giam,
       SUM(h.tong_tien - h.tien_giam) as doanh_thu_thuc
FROM hoa_don h
WHERE h.trang_thai = 'DA_THANH_TOAN'
GROUP BY h.ngay_dat
ORDER BY h.ngay_dat DESC;

-- View: Top phim được xem nhiều nhất
CREATE OR REPLACE VIEW v_top_phim_pho_bien AS
SELECT p.id_phim,
       p.ten_phim,
       p.luot_xem,
       p.danh_gia_trung_binh,
       COUNT(v.id_ve_phim) as so_ve_da_ban
FROM phim p
         LEFT JOIN ve_phim v ON p.id_phim = v.id_phim
GROUP BY p.id_phim, p.ten_phim, p.luot_xem, p.danh_gia_trung_binh
ORDER BY p.luot_xem DESC, p.danh_gia_trung_binh DESC;

-- Views cho hệ thống khuyến mãi
-- View khuyến mãi đang hoạt động
CREATE OR REPLACE VIEW v_khuyen_mai_dang_hoat_dong AS
SELECT 
    km.id_khuyen_mai,
    km.loai_khuyen_mai,
    km.gia_tri,
    km.mo_ta,
    cdk.ten_chien_dich,
    cdk.ngay_bat_dau,
    cdk.ngay_ket_thuc,
    km.so_luong_toi_da,
    km.so_luong_da_su_dung,
    (km.so_luong_toi_da - km.so_luong_da_su_dung) as so_luong_con_lai
FROM khuyen_mai km
JOIN chien_dich_khuyen_mai cdk ON km.id_chien_dich = cdk.id_chien_dich
WHERE cdk.trang_thai = 'HOAT_DONG' 
AND km.trang_thai = 'HOAT_DONG'
AND CURRENT_DATE BETWEEN cdk.ngay_bat_dau AND cdk.ngay_ket_thuc;

-- View thống kê khuyến mãi
CREATE OR REPLACE VIEW v_thong_ke_khuyen_mai AS
SELECT 
    cdk.ten_chien_dich,
    COUNT(km.id_khuyen_mai) as so_khuyen_mai,
    SUM(ls.so_tien_giam) as tong_tien_giam,
    COUNT(ls.id_lich_su) as so_lan_su_dung,
    COUNT(DISTINCT ls.id_khach_hang) as so_khach_hang_su_dung
FROM chien_dich_khuyen_mai cdk
LEFT JOIN khuyen_mai km ON cdk.id_chien_dich = km.id_chien_dich
LEFT JOIN lich_su_khuyen_mai ls ON km.id_khuyen_mai = ls.id_khuyen_mai
GROUP BY cdk.id_chien_dich, cdk.ten_chien_dich;

-- Views cho hệ thống review nâng cao
-- View: Review với media và tags
CREATE OR REPLACE VIEW v_review_chi_tiet AS
SELECT 
    dg.id_danh_gia,
    dg.id_phim,
    p.ten_phim,
    dg.id_khach_hang,
    kh.ten_khach_hang,
    dg.so_sao,
    dg.tieu_de_danh_gia,
    dg.noi_dung_danh_gia,
    dg.phuong_thuc_mua,
    dg.diem_cong,
    dg.co_video,
    dg.so_luot_xem,
    dg.ngay_danh_gia,
    -- Media
    COUNT(DISTINCT rm.id) as so_luong_media,
    COUNT(DISTINCT CASE WHEN rm.loai_media = 'IMAGE' THEN rm.id END) as so_anh,
    COUNT(DISTINCT CASE WHEN rm.loai_media = 'VIDEO' THEN rm.id END) as so_video,
    -- Tags
    string_agg(DISTINCT rt.ten_tag, ', ') as danh_sach_tags,
    -- Badges của khách hàng
    string_agg(DISTINCT ub.ten_badge, ', ') as danh_sach_badges
FROM danh_gia_phim dg
JOIN phim p ON dg.id_phim = p.id_phim
JOIN khach_hang kh ON dg.id_khach_hang = kh.id_khach_hang
LEFT JOIN review_media rm ON dg.id_danh_gia = rm.id_danh_gia
LEFT JOIN review_tags rt ON dg.id_danh_gia = rt.id_danh_gia
LEFT JOIN user_badges ub ON kh.id_khach_hang = ub.id_khach_hang
WHERE dg.trang_thai = 'HOAT_DONG'
GROUP BY dg.id_danh_gia, dg.id_phim, p.ten_phim, dg.id_khach_hang, kh.ten_khach_hang,
         dg.so_sao, dg.tieu_de_danh_gia, dg.noi_dung_danh_gia, dg.phuong_thuc_mua,
         dg.diem_cong, dg.co_video, dg.so_luot_xem, dg.ngay_danh_gia;

-- View: Thống kê review theo phim
CREATE OR REPLACE VIEW v_thong_ke_review_phim AS
SELECT 
    p.id_phim,
    p.ten_phim,
    COUNT(dg.id_danh_gia) as tong_so_review,
    AVG(dg.so_sao) as diem_trung_binh,
    COUNT(CASE WHEN dg.co_video = true THEN 1 END) as so_review_co_video,
    SUM(dg.so_luot_xem) as tong_luot_xem_review,
    SUM(dg.diem_cong) as tong_diem_cong,
    COUNT(DISTINCT dg.id_khach_hang) as so_khach_hang_danh_gia,
    -- AI Summary
    ai.noi_dung_tong_hop,
    ai.danh_gia_tong_the,
    ai.danh_gia_thong_diep,
    ai.danh_gia_kich_ban,
    ai.danh_gia_cam_xuc,
    ai.so_luot_thich as ai_luot_thich,
    ai.so_luot_khong_thich as ai_luot_khong_thich
FROM phim p
LEFT JOIN danh_gia_phim dg ON p.id_phim = dg.id_phim AND dg.trang_thai = 'HOAT_DONG'
LEFT JOIN ai_summaries ai ON p.id_phim = ai.id_phim AND ai.trang_thai = 'HOAT_DONG'
GROUP BY p.id_phim, p.ten_phim, ai.noi_dung_tong_hop, ai.danh_gia_tong_the,
         ai.danh_gia_thong_diep, ai.danh_gia_kich_ban, ai.danh_gia_cam_xuc,
         ai.so_luot_thich, ai.so_luot_khong_thich;

-- View: Top khách hàng có nhiều review
CREATE OR REPLACE VIEW v_top_khach_hang_review AS
SELECT 
    kh.id_khach_hang,
    kh.ten_khach_hang,
    kh.email,
    kh.so_danh_gia,
    kh.diem_tich_luy,
    kh.hang_thanh_vien,
    COUNT(dg.id_danh_gia) as so_review_da_viet,
    AVG(dg.so_sao) as diem_trung_binh_danh_gia,
    SUM(dg.diem_cong) as tong_diem_cong,
    SUM(dg.so_luot_xem) as tong_luot_xem_review,
    COUNT(DISTINCT ub.id) as so_badge,
    string_agg(DISTINCT ub.ten_badge, ', ') as danh_sach_badges
FROM khach_hang kh
LEFT JOIN danh_gia_phim dg ON kh.id_khach_hang = dg.id_khach_hang AND dg.trang_thai = 'HOAT_DONG'
LEFT JOIN user_badges ub ON kh.id_khach_hang = ub.id_khach_hang
WHERE kh.trang_thai = 'HOAT_DONG'
GROUP BY kh.id_khach_hang, kh.ten_khach_hang, kh.email, kh.so_danh_gia,
         kh.diem_tich_luy, kh.hang_thanh_vien
ORDER BY so_review_da_viet DESC, tong_diem_cong DESC;

-- Views cho hệ thống điểm thưởng
-- View: Thống kê điểm thưởng theo khách hàng
CREATE OR REPLACE VIEW v_thong_ke_diem_thuong AS
SELECT 
    kh.id_khach_hang,
    kh.ten_khach_hang,
    kh.email,
    kh.diem_tich_luy,
    kh.hang_thanh_vien,
    COUNT(ls.id) as tong_so_hanh_dong,
    SUM(ls.so_diem) as tong_diem_nhan,
    COUNT(CASE WHEN ls.loai_hanh_dong = 'VIET_REVIEW' THEN 1 END) as so_review,
    COUNT(CASE WHEN ls.loai_hanh_dong = 'XEM_PHIM' THEN 1 END) as so_lan_xem_phim,
    COUNT(CASE WHEN ls.loai_hanh_dong = 'MUA_COMBO' THEN 1 END) as so_lan_mua_combo,
    MAX(ls.ngay_nhan) as lan_cuoi_nhan_diem
FROM khach_hang kh
LEFT JOIN lich_su_diem_thuong ls ON kh.id_khach_hang = ls.id_khach_hang
WHERE kh.trang_thai = 'HOAT_DONG'
GROUP BY kh.id_khach_hang, kh.ten_khach_hang, kh.email, kh.diem_tich_luy, kh.hang_thanh_vien
ORDER BY tong_diem_nhan DESC;

-- View: Top khách hàng theo hạng thành viên
CREATE OR REPLACE VIEW v_top_khach_hang_theo_hang AS
SELECT 
    hang_thanh_vien,
    COUNT(*) as so_khach_hang,
    AVG(diem_tich_luy) as diem_trung_binh,
    MIN(diem_tich_luy) as diem_thap_nhat,
    MAX(diem_tich_luy) as diem_cao_nhat,
    SUM(diem_tich_luy) as tong_diem
FROM khach_hang
WHERE trang_thai = 'HOAT_DONG'
GROUP BY hang_thanh_vien
ORDER BY 
    CASE hang_thanh_vien
        WHEN 'KIM_CUONG' THEN 1
        WHEN 'VANG' THEN 2
        WHEN 'BAC' THEN 3
        WHEN 'DONG' THEN 4
    END;

-- View: Lịch sử điểm thưởng chi tiết
CREATE OR REPLACE VIEW v_lich_su_diem_thuong_chi_tiet AS
SELECT 
    ls.id,
    ls.id_khach_hang,
    kh.ten_khach_hang,
    ls.loai_hanh_dong,
    ls.so_diem,
    ls.mo_ta,
    ls.id_tham_chieu,
    ls.ngay_nhan,
    qt.ten_quy_tac,
    qt.dieu_kien
FROM lich_su_diem_thuong ls
JOIN khach_hang kh ON ls.id_khach_hang = kh.id_khach_hang
LEFT JOIN quy_tac_diem_thuong qt ON ls.id_quy_tac = qt.id
ORDER BY ls.ngay_nhan DESC;

-- Views cho hệ thống chat
-- View: Danh sách phòng chat với thông tin chi tiết
CREATE OR REPLACE VIEW v_chi_tiet_phong_chat AS
SELECT 
    pc.id_phong_chat,
    pc.ma_phong_chat,
    pc.ten_phong_chat,
    pc.loai_phong_chat,
    pc.id_khach_hang,
    kh.ten_khach_hang as ten_khach_hang,
    kh.email as email_khach_hang,
    pc.id_nhan_vien,
    nv.ten_nhan_vien as ten_nhan_vien,
    pc.dang_hoat_dong,
    pc.thoi_gian_tin_nhan_cuoi,
    pc.thoi_gian_tao,
    pc.thoi_gian_dong,
    pc.trang_thai,
    pc.muc_do_uu_tien,
    pc.nhan_dan,
    (SELECT COUNT(*) FROM tin_nhan_chat tnc WHERE tnc.ma_phong_chat = pc.ma_phong_chat AND tnc.da_doc = false AND tnc.da_xoa = false) as so_tin_nhan_chua_doc,
    (SELECT tnc.noi_dung_tin_nhan FROM tin_nhan_chat tnc WHERE tnc.ma_phong_chat = pc.ma_phong_chat AND tnc.da_xoa = false ORDER BY tnc.thoi_gian_tao DESC LIMIT 1) as tin_nhan_cuoi
FROM phong_chat pc
LEFT JOIN khach_hang kh ON pc.id_khach_hang = kh.id_khach_hang
LEFT JOIN nhan_vien nv ON pc.id_nhan_vien = nv.id_nhan_vien
ORDER BY pc.thoi_gian_tin_nhan_cuoi DESC;

-- View: Thống kê chat theo ngày
CREATE OR REPLACE VIEW v_thong_ke_chat_theo_ngay AS
SELECT 
    DATE(tnc.thoi_gian_tao) as ngay,
    COUNT(*) as tong_tin_nhan,
    COUNT(DISTINCT pc.ma_phong_chat) as so_phong_chat,
    COUNT(DISTINCT tnc.id_nguoi_gui) as so_nguoi_dung,
    COUNT(CASE WHEN tnc.loai_nguoi_gui = 'KHACH_HANG' THEN 1 END) as tin_nhan_khach_hang,
    COUNT(CASE WHEN tnc.loai_nguoi_gui IN ('NHAN_VIEN', 'QUAN_TRI') THEN 1 END) as tin_nhan_nhan_vien,
    COUNT(CASE WHEN tnc.loai_nguoi_gui = 'HE_THONG' THEN 1 END) as tin_nhan_he_thong
FROM tin_nhan_chat tnc
JOIN phong_chat pc ON tnc.ma_phong_chat = pc.ma_phong_chat
WHERE tnc.da_xoa = false
GROUP BY DATE(tnc.thoi_gian_tao)
ORDER BY ngay DESC;

-- View: Phòng chat chưa có nhân viên
CREATE OR REPLACE VIEW v_phong_chat_chua_co_nhan_vien AS
SELECT 
    pc.*,
    kh.ten_khach_hang,
    kh.email,
    (SELECT COUNT(*) FROM tin_nhan_chat tnc WHERE tnc.ma_phong_chat = pc.ma_phong_chat AND tnc.da_xoa = false) as so_tin_nhan,
    (SELECT tnc.thoi_gian_tao FROM tin_nhan_chat tnc WHERE tnc.ma_phong_chat = pc.ma_phong_chat AND tnc.da_xoa = false ORDER BY tnc.thoi_gian_tao DESC LIMIT 1) as hoat_dong_cuoi
FROM phong_chat pc
JOIN khach_hang kh ON pc.id_khach_hang = kh.id_khach_hang
WHERE pc.id_nhan_vien IS NULL AND pc.trang_thai = 'MO' AND pc.dang_hoat_dong = true
ORDER BY pc.thoi_gian_tao ASC;


-- Insert dữ liệu cho bảng Role
INSERT INTO vai_tro (ten_vai_tro, trang_thai)
VALUES ('Quản lý', 'HOAT_DONG'),
       ('Nhân viên bán vé', 'HOAT_DONG'),
       ('Khách hàng', 'HOAT_DONG');

-- Insert dữ liệu cho bảng Avatars
INSERT INTO avatars (ten_avatar, url_avatar, mo_ta, trang_thai) VALUES 
('Avatar 1', 'https://i.pinimg.com/736x/3f/2d/b3/3f2db3729ca072ae07d46e6cb27051d6.jpg', 'Avatar mèo há mồm', true),
('Avatar 2', 'https://i.pinimg.com/736x/f6/e2/d2/f6e2d276eb31754189a873122d4ea428.jpg', 'Avatar chuot sợ hãi', true),
('Avatar 3', 'https://i.pinimg.com/736x/57/ed/10/57ed10178667bab8f5cca8ec105f3a2c.jpg', 'Avatar chuột quân đội', true),
('Avatar 4', 'https://i.pinimg.com/1200x/9f/2b/f9/9f2bf9418bf23ddafd13c3698043c05d.jpg', 'Avatar mèo đeo tai nghe lạnh lùng', true),
('Avatar 5', 'https://i.pinimg.com/736x/20/88/dd/2088ddf87de902666d606a70c55ed6fb.jpg', 'Avatar mèo phi công', true),
('Avatar 6', 'https://i.pinimg.com/1200x/9c/ed/e6/9cede6e74bf3a55f75a76d16de83f7de.jpg', 'Avatar mèo xinh gái', true),
('Avatar 7', 'https://i.pinimg.com/736x/b5/70/2a/b5702afe9a653afbe141b3e02f39159e.jpg', 'Avatar chuột hi chào cậu', true),
('Avatar 8', 'https://i.pinimg.com/736x/f1/b1/4b/f1b14b15001d68601d856dcfb014dc90.jpg', 'Avatar mèo suy đét', true),
('Avatar 9', 'https://i.pinimg.com/736x/8f/fd/69/8ffd691af753664fc3e5f9e80de5fddb.jpg', 'Avatar mèo tất tình', true),
('Avatar Mặc Định', 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png', 'Avatar mặc định cho người dùng mới', true);


-- Insert dữ liệu  bảng RapChieu
INSERT INTO rap_chieu (ten_rap_chieu, dia_chi, trang_thai, so_dien_thoai, mo_ta, so_phong_chieu, tong_so_ghe, khu_vuc, thanh_pho)
VALUES
    ('Dev Cinemas Xuân Thủy',
     'Tầng 4, AEON Xuân Thủy - Mipec Building, số 122 - 124 Xuân Thủy, Phường Nghĩa Đô, TP Hà Nội',
     'HOAT_DONG', '0333023183', 'Rạp chiếu phim hiện đại với công nghệ IMAX', 10, 1000, 'Miền Bắc', 'Hà Nội'),

    ('Dev Cinemas Tây Sơn',
     'Tầng 5, Tòa MIPEC 229 Tây Sơn, Phường Kim Liên, TP Hà Nội',
     'HOAT_DONG', '0976894773', 'Rạp chiếu phim cao cấp với âm thanh Dolby Atmos', 10, 900, 'Miền Bắc', 'Hà Nội'),

    ('Dev Cinemas Vĩnh Yên',
     'Khách sạn Quốc tế Modena by Fraser, số 99 đường Lý Bôn, Phường Vĩnh Phúc, tỉnh Phú Thọ',
     'HOAT_DONG', '0977632215', 'Rạp chiếu phim tại khách sạn 5 sao', 10, 800, 'Miền Bắc', 'Phú Thọ'),

    ('Dev Cinemas Ung Văn Khiêm',
     'Tầng trệt, toà nhà Pax Sky, 26 Ung Văn Khiêm, Phường Thạnh Mỹ Tây, TP Hồ Chí Minh',
     'HOAT_DONG', '0969874873', 'Rạp chiếu phim hiện đại tại TP.HCM', 10, 1000, 'Miền Nam', 'TP Hồ Chí Minh'),

    ('Dev Cinemas Lào Cai',
     'Tầng 2, Go Lào Cai, đại lộ Trần Hưng Đạo, đường H1, tiểu khu đô thị 13, phường Cam Đường, tỉnh Lào Cai',
     'HOAT_DONG', '0358968970', 'Rạp chiếu phim tại trung tâm thương mại Go Lào Cai', 10, 800, 'Miền Bắc', 'Lào Cai'),

    ('Dev Cinemas Trần Quang Khải',
     'Tầng 3, Tòa nhà Trần Quang Khải, 72 Trần Quang Khải, Phường Tân Định, Quận 1, TP Hồ Chí Minh',
     'HOAT_DONG', '1900638362', 'Rạp chiếu phim cao cấp tại Quận 1', 10, 1000, 'Miền Nam', 'TP Hồ Chí Minh'),

    ('Dev Cinemas TRMall Phú Quốc',
     'Tầng 3, TRMall Phú Quốc, đường Trần Hưng Đạo, phường Dương Đông, TP Phú Quốc, tỉnh Kiên Giang',
     'HOAT_DONG', '0983474440', 'Rạp chiếu phim tại đảo ngọc Phú Quốc', 10, 900, 'Miền Nam', 'Kiên Giang'),

    ('Dev Cinemas Empire Bình Dương',
     'Tầng 4, Empire City, 631 Đại lộ Bình Dương, phường An Phú, TP Thủ Dầu Một, tỉnh Bình Dương',
     'HOAT_DONG', '0784531525', 'Rạp chiếu phim tại Empire City Bình Dương', 10, 1000, 'Miền Nam', 'Bình Dương'),

    ('Dev Cinemas Quang Trung',
     'Tầng 3, TTTM Quang Trung, 274 Quang Trung, Phường 10, Quận Gò Vấp, TP Hồ Chí Minh',
     'HOAT_DONG', '0706075509', 'Rạp chiếu phim tại TTTM Quang Trung', 10, 900, 'Miền Nam', 'TP Hồ Chí Minh'),

    ('Dev Cinemas Giải Phóng',
     'Tầng 4, TTTM Giải Phóng, 590 Giải Phóng, Phường Giáp Bát, Quận Hoàng Mai, TP Hà Nội',
     'HOAT_DONG', '0585680360', 'Rạp chiếu phim tại TTTM Giải Phóng', 10, 1000, 'Miền Bắc', 'Hà Nội'),

    ('Dev Cinemas Thanh Xuân',
     'Tầng 3, TTTM Thanh Xuân, 234 Lê Văn Lương, Phường Thanh Xuân Trung, Quận Thanh Xuân, TP Hà Nội',
     'HOAT_DONG', '0824812878', 'Rạp chiếu phim tại TTTM Thanh Xuân', 10, 900, 'Miền Bắc', 'Hà Nội'),

    ('Dev Cinemas Mỹ Đình',
     'Tầng 4, TTTM Mỹ Đình, 15 Phạm Hùng, Phường Mỹ Đình 1, Quận Nam Từ Liêm, TP Hà Nội',
     'HOAT_DONG', '0866154610', 'Rạp chiếu phim tại TTTM Mỹ Đình', 10, 900, 'Miền Bắc', 'Hà Nội'),

    ('Dev Cinemas Đan Phượng',
     'Tầng 3, TTTM Đan Phượng, 123 Quốc lộ 32, thị trấn Phùng, huyện Đan Phượng, TP Hà Nội',
     'HOAT_DONG', '0983901714', 'Rạp chiếu phim tại TTTM Đan Phượng', 10, 800, 'Miền Bắc', 'Hà Nội'),

    ('Dev Cinemas Thái Nguyên',
     'Tầng 4, TTTM Thái Nguyên, 456 đường Lương Ngọc Quyến, phường Tân Thịnh, TP Thái Nguyên',
     'HOAT_DONG', '0867460053', 'Rạp chiếu phim tại TTTM Thái Nguyên', 10, 800, 'Miền Bắc', 'Thái Nguyên'),

    ('Dev Cinemas Thanh Hóa',
     'Tầng 3, TTTM Thanh Hóa, 789 đường Trần Phú, phường Điện Biên, TP Thanh Hóa',
     'HOAT_DONG', '0325360249', 'Rạp chiếu phim tại TTTM Thanh Hóa', 10, 900, 'Miền Bắc', 'Thanh Hóa');


-- Insert dữ liệu cho bảng PhongChieu
INSERT INTO phong_chieu (ten_phong_chieu, dien_tich_phong, trang_thai, id_rap_chieu)
VALUES
    -- Rạp 1: Dev Cinemas Xuân Thủy
    ('Phòng 1', 150.0, 'HOAT_DONG', 1),
    ('Phòng 2', 120.0, 'HOAT_DONG', 1),
    ('Phòng 3', 180.0, 'HOAT_DONG', 1),
    ('Phòng 4', 170.0, 'HOAT_DONG', 1),
    ('Phòng 5', 160.0, 'HOAT_DONG', 1),
    ('Phòng 6', 150.0, 'HOAT_DONG', 1),
    ('Phòng 7', 180.0, 'HOAT_DONG', 1),
    ('Phòng 8', 170.0, 'HOAT_DONG', 1),
    ('Phòng 9', 160.0, 'HOAT_DONG', 1),
    ('Phòng 10', 150.0, 'HOAT_DONG', 1),

    -- Rạp 2: Dev Cinemas Tây Sơn
    ('Phòng 1', 130.0, 'HOAT_DONG', 2),
    ('Phòng 2', 140.0, 'BAO_TRI', 2),
    ('Phòng 3', 180.0, 'HOAT_DONG', 2),
    ('Phòng 4', 170.0, 'HOAT_DONG', 2),
    ('Phòng 5', 160.0, 'HOAT_DONG', 2),
    ('Phòng 6', 150.0, 'HOAT_DONG', 2),
    ('Phòng 7', 180.0, 'HOAT_DONG', 2),
    ('Phòng 8', 170.0, 'HOAT_DONG', 2),
    ('Phòng 9', 160.0, 'HOAT_DONG', 2),
    ('Phòng 10', 150.0, 'HOAT_DONG', 2),

    -- Rạp 3: Dev Cinemas Vĩnh Yên
    ('Phòng 1', 145.0, 'HOAT_DONG', 3),
    ('Phòng 2', 140.0, 'BAO_TRI', 3),
    ('Phòng 3', 180.0, 'HOAT_DONG', 3),
    ('Phòng 4', 170.0, 'HOAT_DONG', 3),
    ('Phòng 5', 160.0, 'HOAT_DONG', 3),
    ('Phòng 6', 150.0, 'HOAT_DONG', 3),
    ('Phòng 7', 180.0, 'HOAT_DONG', 3),
    ('Phòng 8', 170.0, 'HOAT_DONG', 3),
    ('Phòng 9', 160.0, 'HOAT_DONG', 3),
    ('Phòng 10', 150.0, 'HOAT_DONG', 3),

    -- Rạp 4: Dev Cinemas Ung Văn Khiêm
    ('Phòng 1', 160.0, 'HOAT_DONG', 4),
    ('Phòng 2', 150.0, 'HOAT_DONG', 4),
    ('Phòng 3', 140.0, 'HOAT_DONG', 4),
    ('Phòng 4', 170.0, 'HOAT_DONG', 4),
    ('Phòng 5', 160.0, 'HOAT_DONG', 4),
    ('Phòng 6', 150.0, 'HOAT_DONG', 4),
    ('Phòng 7', 180.0, 'HOAT_DONG', 4),
    ('Phòng 8', 170.0, 'HOAT_DONG', 4),
    ('Phòng 9', 160.0, 'HOAT_DONG', 4),
    ('Phòng 10', 150.0, 'HOAT_DONG', 4),

    -- Rạp 5: Dev Cinemas Lào Cai
    ('Phòng 1', 130.0, 'HOAT_DONG', 5),
    ('Phòng 2', 120.5, 'BAO_TRI', 5),
    ('Phòng 3', 140.0, 'HOAT_DONG', 5),
    ('Phòng 4', 170.0, 'HOAT_DONG', 5),
    ('Phòng 5', 160.0, 'HOAT_DONG', 5),
    ('Phòng 6', 150.0, 'HOAT_DONG', 5),
    ('Phòng 7', 180.0, 'HOAT_DONG', 5),
    ('Phòng 8', 170.0, 'HOAT_DONG', 5),
    ('Phòng 9', 160.0, 'HOAT_DONG', 5),
    ('Phòng 10', 150.0, 'HOAT_DONG', 5),

    -- Rạp 6: Dev Cinemas Trần Quang Khải
    ('Phòng 1', 180.0, 'HOAT_DONG', 6),
    ('Phòng 2', 170.0, 'HOAT_DONG', 6),
    ('Phòng 3', 160.0, 'HOAT_DONG', 6),
    ('Phòng 4', 150.0, 'HOAT_DONG', 6),
    ('Phòng 5', 160.0, 'HOAT_DONG', 6),
    ('Phòng 6', 150.0, 'HOAT_DONG', 6),
    ('Phòng 7', 180.0, 'HOAT_DONG', 6),
    ('Phòng 8', 170.0, 'HOAT_DONG', 6),
    ('Phòng 9', 160.0, 'HOAT_DONG', 6),
    ('Phòng 10', 150.0, 'HOAT_DONG', 6),

    -- Rạp 7: Dev Cinemas TRMall Phú Quốc
    ('Phòng 1', 140.0, 'HOAT_DONG', 7),
    ('Phòng 2', 130.0, 'HOAT_DONG', 7),
    ('Phòng 3', 160.0, 'HOAT_DONG', 7),
    ('Phòng 4', 150.0, 'HOAT_DONG', 7),
    ('Phòng 5', 160.0, 'HOAT_DONG', 7),
    ('Phòng 6', 150.0, 'HOAT_DONG', 7),
    ('Phòng 7', 180.0, 'HOAT_DONG', 7),
    ('Phòng 8', 170.0, 'HOAT_DONG', 7),
    ('Phòng 9', 160.0, 'HOAT_DONG', 7),
    ('Phòng 10', 150.0, 'HOAT_DONG', 7),

    -- Rạp 8: Dev Cinemas Empire Bình Dương
    ('Phòng 1', 160.0, 'HOAT_DONG', 8),
    ('Phòng 2', 150.0, 'HOAT_DONG', 8),
    ('Phòng 3', 140.0, 'HOAT_DONG', 8),
    ('Phòng 4', 150.0, 'HOAT_DONG', 8),
    ('Phòng 5', 160.0, 'HOAT_DONG', 8),
    ('Phòng 6', 150.0, 'HOAT_DONG', 8),
    ('Phòng 7', 180.0, 'HOAT_DONG', 8),
    ('Phòng 8', 170.0, 'HOAT_DONG', 8),
    ('Phòng 9', 160.0, 'HOAT_DONG', 8),
    ('Phòng 10', 150.0, 'HOAT_DONG', 8),

    -- Rạp 9: Dev Cinemas Quang Trung
    ('Phòng 1', 120.0, 'HOAT_DONG', 9),
    ('Phòng 2', 110.0, 'HOAT_DONG', 9),
    ('Phòng 3', 140.0, 'HOAT_DONG', 9),
    ('Phòng 4', 150.0, 'HOAT_DONG', 9),
    ('Phòng 5', 160.0, 'HOAT_DONG', 9),
    ('Phòng 6', 150.0, 'HOAT_DONG', 9),
    ('Phòng 7', 180.0, 'HOAT_DONG', 9),
    ('Phòng 8', 170.0, 'HOAT_DONG', 9),
    ('Phòng 9', 160.0, 'HOAT_DONG', 9),
    ('Phòng 10', 150.0, 'HOAT_DONG', 9),

    -- Rạp 10: Dev Cinemas Giải Phóng
    ('Phòng 1', 140.0, 'HOAT_DONG', 10),
    ('Phòng 2', 130.0, 'HOAT_DONG', 10),
    ('Phòng 3', 140.0, 'HOAT_DONG', 10),
    ('Phòng 4', 150.0, 'HOAT_DONG', 10),
    ('Phòng 5', 160.0, 'HOAT_DONG', 10),
    ('Phòng 6', 150.0, 'HOAT_DONG', 10),
    ('Phòng 7', 180.0, 'HOAT_DONG', 10),
    ('Phòng 8', 170.0, 'HOAT_DONG', 10),
    ('Phòng 9', 160.0, 'HOAT_DONG', 10),
    ('Phòng 10', 150.0, 'HOAT_DONG', 10),

    -- Rạp 11: Dev Cinemas Thanh Xuân
    ('Phòng 1', 150.0, 'HOAT_DONG', 11),
    ('Phòng 2', 140.0, 'HOAT_DONG', 11),
    ('Phòng 3', 140.0, 'HOAT_DONG', 11),
    ('Phòng 4', 150.0, 'HOAT_DONG', 11),
    ('Phòng 5', 160.0, 'HOAT_DONG', 11),
    ('Phòng 6', 150.0, 'HOAT_DONG', 11),
    ('Phòng 7', 180.0, 'HOAT_DONG', 11),
    ('Phòng 8', 170.0, 'HOAT_DONG', 11),
    ('Phòng 9', 160.0, 'HOAT_DONG', 11),
    ('Phòng 10', 150.0, 'HOAT_DONG', 11),

    -- Rạp 12: Dev Cinemas Mỹ Đình
    ('Phòng 1', 160.0, 'HOAT_DONG', 12),
    ('Phòng 2', 150.0, 'HOAT_DONG', 12),
    ('Phòng 3', 140.0, 'HOAT_DONG', 12),
    ('Phòng 4', 150.0, 'HOAT_DONG', 12),
    ('Phòng 5', 160.0, 'HOAT_DONG', 12),
    ('Phòng 6', 150.0, 'HOAT_DONG', 12),
    ('Phòng 7', 180.0, 'HOAT_DONG', 12),
    ('Phòng 8', 170.0, 'HOAT_DONG', 12),
    ('Phòng 9', 160.0, 'HOAT_DONG', 12),
    ('Phòng 10', 150.0, 'HOAT_DONG', 12),

    -- Rạp 13: Dev Cinemas Đan Phượng
    ('Phòng 1', 120.0, 'HOAT_DONG', 13),
    ('Phòng 2', 150.0, 'HOAT_DONG', 13),
    ('Phòng 3', 140.0, 'HOAT_DONG', 13),
    ('Phòng 4', 150.0, 'HOAT_DONG', 13),
    ('Phòng 5', 160.0, 'HOAT_DONG', 13),
    ('Phòng 6', 150.0, 'HOAT_DONG', 13),
    ('Phòng 7', 180.0, 'HOAT_DONG', 13),
    ('Phòng 8', 170.0, 'HOAT_DONG', 13),
    ('Phòng 9', 160.0, 'HOAT_DONG', 13),
    ('Phòng 10', 150.0, 'HOAT_DONG', 13),

    -- Rạp 14: Dev Cinemas Thái Nguyên
    ('Phòng 1', 140.0, 'HOAT_DONG', 14),
    ('Phòng 2', 130.0, 'HOAT_DONG', 14),
    ('Phòng 3', 140.0, 'HOAT_DONG', 14),
    ('Phòng 4', 150.0, 'HOAT_DONG', 14),
    ('Phòng 5', 160.0, 'HOAT_DONG', 14),
    ('Phòng 6', 150.0, 'HOAT_DONG', 14),
    ('Phòng 7', 180.0, 'HOAT_DONG', 14),
    ('Phòng 8', 170.0, 'HOAT_DONG', 14),
    ('Phòng 9', 160.0, 'HOAT_DONG', 14),
    ('Phòng 10', 150.0, 'HOAT_DONG', 14),

    -- Rạp 15: Dev Cinemas Thanh Hóa
    ('Phòng 1', 150.0, 'HOAT_DONG', 15),
    ('Phòng 2', 140.0, 'HOAT_DONG', 15),
    ('Phòng 3', 140.0, 'HOAT_DONG', 15),
    ('Phòng 4', 150.0, 'HOAT_DONG', 15),
    ('Phòng 5', 160.0, 'HOAT_DONG', 15),
    ('Phòng 6', 150.0, 'HOAT_DONG', 15),
    ('Phòng 7', 180.0, 'HOAT_DONG', 15),
    ('Phòng 8', 170.0, 'HOAT_DONG', 15),
    ('Phòng 9', 160.0, 'HOAT_DONG', 15),
    ('Phòng 10', 150.0, 'HOAT_DONG', 15);


-- Insert dữ liệu mẫu cho bảng Phim
INSERT INTO phim (ten_phim, mo_ta, thoi_luong, ngay_phat_hanh, trang_thai, dinh_dang, ngay_tao,
                  tuoi_gioi_han, nam_san_xuat, do_pho_bien, gia_ve_co_ban)
VALUES
-- ĐANG CHIẾU
('Nhà Bà Nữ', 'Một bộ phim tâm lý hài hước về cuộc sống gia đình Việt Nam', 120, '2025-07-10', 'DANG_CHIEU', '2D', '2025-07-01', 'T13', 2025, 'PHO_BIEN', 50000.00),
('Lật Mặt 6: Tấm Vé Định Mệnh', 'Phim hành động kịch tính với nhiều tình tiết bất ngờ', 137, '2025-06-20', 'DANG_CHIEU', '3D', '2025-06-10', 'T16', 2025, 'PHO_BIEN', 60000.00),
('Đào, Phở và Piano', 'Phim lịch sử về Hà Nội thời kháng chiến', 90, '2025-08-01', 'DANG_CHIEU', '2D', '2025-07-20', 'P', 2025, 'PHO_BIEN', 55000.00),
('The Lion King', 'Bản live-action phim hoạt hình nổi tiếng', 118, '2025-07-25', 'DANG_CHIEU', '2D', '2025-07-15', 'P', 2025, 'PHO_BIEN', 50000.00),
('Joker', 'Câu chuyện về Joker - phản anh hùng', 122, '2025-07-30', 'DANG_CHIEU', 'IMAX', '2025-07-15', 'T18', 2025, 'PHO_BIEN', 80000.00),
('Minions: Rise of Gru', 'Phim hoạt hình hài hước cho trẻ em', 90, '2025-08-05', 'DANG_CHIEU', '3D', '2025-07-25', 'P', 2025, 'PHO_BIEN', 60000.00),
('1917', 'Phim chiến tranh 1 cú máy', 119, '2025-08-10', 'DANG_CHIEU', 'IMAX', '2025-08-01', 'T16', 2025, 'PHO_BIEN', 80000.00),
('Barbie', 'Cuộc sống búp bê bước ra thế giới thật', 114, '2025-04-21', 'DANG_CHIEU', '2D', '2025-04-10', 'P', 2025, 'PHO_BIEN', 50000.00),

-- NGƯNG CHIẾU
('Avengers: Endgame', 'Phim siêu anh hùng kết thúc giai đoạn 3 của MCU', 181, '2025-01-15', 'NGUNG_CHIEU', 'IMAX', '2025-01-05', 'T13', 2025, 'PHO_BIEN', 80000.00),
('Fast & Furious 9', 'Phim hành động tốc độ cao', 145, '2025-03-12', 'NGUNG_CHIEU', '3D', '2025-03-01', 'T16', 2025, 'PHO_BIEN', 70000.00),
('Frozen II', 'Phim hoạt hình của Disney', 103, '2025-02-10', 'NGUNG_CHIEU', '2D', '2025-02-01', 'P', 2025, 'PHO_BIEN', 50000.00),
('Interstellar', 'Du hành vũ trụ và thời gian', 169, '2025-02-20', 'NGUNG_CHIEU', 'IMAX', '2025-02-10', 'T16', 2025, 'PHO_BIEN', 80000.00),
('Conan Movie 24', 'Thám tử lừng danh Conan phần 24', 110, '2025-03-28', 'NGUNG_CHIEU', '2D', '2025-03-18', 'T13', 2025, 'PHO_BIEN', 55000.00),
('Aquaman', 'Vị vua biển cả và cuộc chiến bảo vệ đại dương', 143, '2025-01-25', 'NGUNG_CHIEU', '3D', '2025-01-15', 'T13', 2025, 'PHO_BIEN', 70000.00),

-- SẮP CHIẾU
    ('Parasite', 'Phim tâm lý xã hội đoạt giải Oscar', 132, '2025-09-18', 'SAP_CHIEU', '2D', '2025-08-10', 'T16', 2025, 'PHO_BIEN', 60000.00);

DELETE FROM trailer;
INSERT INTO trailer (url, id_phim)
VALUES ('https://www.youtube.com/watch?v=IkaP0KJWTsQ', 1),  -- Nhà Bà Nữ
       ('https://www.youtube.com/watch?v=L-XhraxUsAs', 2),   -- Lật Mặt 6
       ('https://www.youtube.com/watch?v=4sZj4aeYUCA', 3),   -- Đào, Phở và Piano
       ('https://www.youtube.com/watch?v=qn1t_biQigc', 4),   -- The Lion King
       ('https://www.youtube.com/watch?v=FUK2kdPsBws', 5),   -- Joker
       ('https://www.youtube.com/watch?v=xJgAypHXCZo', 6),   -- Minions
       ('https://www.youtube.com/watch?v=5xH0HfJHsaY', 7),   -- 1917
       ('https://www.youtube.com/watch?v=7TavVZMewpY', 8),   -- Barbie
       ('https://www.youtube.com/watch?v=zAGVQLHvwOY', 9),   -- Avengers
       ('https://www.youtube.com/watch?v=6DxjJzmYsXo', 10),   -- Fast & Furious
       ('https://www.youtube.com/watch?v=YqNYrYUiMfg', 11),   -- Frozen II
       ('https://www.youtube.com/watch?v=zSWdZVtXT7E', 12),   -- Interstellar
       ('https://www.youtube.com/watch?v=HSow7Ep6l_4', 13),   -- Conan
       ('https://www.youtube.com/watch?v=pBk4NYhWNMM', 14),   -- Aquaman
       ('https://www.youtube.com/watch?v=WDkg3h8PCVU', 15);   -- Parasite



-- Insert dữ liệu mẫu cho bảng TheLoai
INSERT INTO the_loai (ten_the_loai)
VALUES ('Hài hước'),
       ('Hành động'),
       ('Siêu anh hùng'),
       ('Lịch sử'),
       ('Tâm lý'),
       ('Kinh dị'),
       ('Phiêu lưu'),
       ('Hoạt hình'),
       ('Tình cảm'),
       ('Viễn tưởng'),
       ('Tài liệu'),
       ('Chiến tranh'),
       ('Gia đình'),
       ('Pháp lý'),
       ('Cổ trang'),
       ('Học đường'),
       ('Võ thuật'),
       ('Trinh thám');

-- Insert dữ liệu mẫu cho bảng Phim_TheLoai
INSERT INTO phim_the_loai (id_phim, id_the_loai_phim)
VALUES (1, 1),   -- Nhà Bà Nữ: Hài hước + tâm lý + gia đình
       (1, 5),
       (1, 13),
       (2, 2),   -- Lật Mặt 6: Hành động
       (3, 4),   -- Đào, Phở và Piano: Lịch sử
       (4, 8),   -- The Lion King: Hoạt hình + gia đình
       (4, 9),   -- The Lion King: Tình cảm
       (5, 2),   -- Joker: Hành động + tâm lý
       (5, 5),
       (6, 8),   -- Minions: Hoạt hình + hài hước
       (6, 1),
       (7, 12),  -- 1917: Chiến tranh
       (8, 8),   -- Barbie: Hoạt hình + tình cảm
       (8, 9),
       (9, 2),   -- Avengers: Hành động + siêu anh hùng
       (9, 3),
       (10, 2),   -- Fast & Furious: Hành động
       (11, 8),   -- Frozen II: Hoạt hình + tình cảm
       (11, 9),
       (12, 10),  -- Interstellar: Viễn tưởng + tâm lý
       (12, 5),
       (13, 17),  -- Conan: Trinh thám + hành động
       (13, 2),
       (14, 8),   -- Aquaman: Hoạt hình + tình cảm
       (14, 9),
       (15, 2);   -- Parasite: Hành động-- Aquaman: Hành động


-- Insert dữ liệu mẫu cho bảng DaoDien
INSERT INTO dao_dien (ten_dao_dien)
VALUES ('Trần Ngọc Giàu'),
       ('Lý Hải'),
       ('Chuc Tự Đan'),
       ('Phạm Đông Hồng'),
       ('Vương Hữu Thạc'),
       ('Lý Nhất Đồng'),
       ('Lưu Vũ Ninh'),
       ('Bong Joon Ho'),
       ('Đại Lộ Oa'),
       ('Thường Hoa Sâm'),
       ('Mã Nguyệt'),
       ('Trương Hàng Duệ'),
       ('Vương Dĩ Luân'),
       ('Lư Phương Sinh'),
       ('Nhậm Mẫn');


-- Insert dữ liệu mẫu cho bảng Phim_DaoDien
INSERT INTO phim_dao_dien (id_phim, id_dao_dien)
VALUES (1, 1),  -- Nhà Bà Nữ: Trần Ngọc Giàu
       (2, 2),  -- Lật Mặt 6: Lý Hải
       (3, 3),  -- Đào, Phở và Piano: Chuc Tự Đan
       (4, 4),  -- The Lion King: Phạm Đông Hồng
       (5, 5),  -- Joker: Vương Hữu Thạc
       (6, 6),  -- Minions: Lý Nhất Đồng
       (7, 7),  -- 1917: Lưu Vũ Ninh
       (8, 8),  -- Barbie: Bong Joon Ho
       (9, 9),  -- Avengers: Đại Lộ Oa
       (10, 10), -- Fast & Furious: Thường Hoa Sâm
       (11, 11), -- Frozen II: Mã Nguyệt
       (12, 12), -- Interstellar: Trương Hàng Duệ
       (13, 13), -- Conan: Vương Dĩ Luân
       (14, 14), -- Aquaman: Lư Phương Sinh
       (15, 15); -- Parasite: Nhậm Mẫn


-- Insert dữ liệu mẫu cho bảng DienVien
INSERT INTO dien_vien (ten_dien_vien)
VALUES ('Trấn Thành'),
       ('Ngọc Giàu'),
       ('Trường Giang'),
       ('Lý Lan Địch'),
       ('Nguyễn Thụy Anh'),
       ('Hứa Hàm Chi'),
       ('Đăng Vi'),
       ('Trương Vãn ý'),
       ('Emma Stone'),
       ('Tăng Thuấn Hy'),
       ('Tom Holland'),
       ('Zendaya'),
       ('Ryan Reynolds'),
       ('Anne Hathaway'),
       ('Lee Min Ho'),
       ('Bạch Lộc'),
       ('Ngao Thụy Bằng'),
       ('Trương Lăng Hách'),
       ('Lý Quân Nhuệ'),
       ('Triệu Lộ Tư'),
       ('Vương Sở Nhiên');


-- Insert dữ liệu mẫu cho bảng Phim_DienVien
INSERT INTO phim_dien_vien (id_phim, id_dien_vien)
VALUES (1, 1),  -- Nhà Bà Nữ
       (2, 2),  -- Lật Mặt 6
       (3, 3),  -- Đào, Phở và Piano
       (4, 4),  -- The Lion King
       (5, 5),  -- Joker
       (6, 6),  -- Minions
       (7, 7),  -- 1917
       (8, 8),  -- Barbie
       (9, 9),  -- Avengers
       (10, 10), -- Fast & Furious
       (11, 11), -- Frozen II
       (12, 12), -- Interstellar
       (13, 13), -- Conan
       (14, 14), -- Aquaman
       (15, 15); -- Parasite


-- Insert dữ liệu mẫu cho bảng HinhAnh
INSERT INTO hinh_anh (ten_hinh_anh, loai_hinh_anh, url, id_phim)
VALUES ('poster_nha_ba_nu.jpg', 'POSTER', '/images/posters/', 1),
       ('banner_nha_ba_nu.jpg', 'BANNER', '/images/banners/', 1),
       ('poster_lat_mat_6.jpg', 'POSTER', '/images/posters/', 2),
       ('banner_lat_mat_6.jpg', 'BANNER', '/images/banners/', 2),
       ('poster_dao_pho_piano.jpg', 'POSTER', '/images/posters/', 3),
       ('banner_dao_pho_piano.jpg', 'BANNER', '/images/banners/', 3),
       ('poster_lion_king.jpg', 'POSTER', '/images/posters/', 4),
       ('banner_lion_king.jpg', 'BANNER', '/images/banners/', 4),
       ('poster_joker.jpg', 'POSTER', '/images/posters/', 5),
       ('banner_joker.jpg', 'BANNER', '/images/banners/', 5),
       ('poster_minions.jpg', 'POSTER', '/images/posters/', 6),
       ('banner_minions.jpg', 'BANNER', '/images/banners/', 6),
       ('poster_1917.jpg', 'POSTER', '/images/posters/', 7),
       ('banner_1917.jpg', 'BANNER', '/images/banners/', 7),
       ('poster_barbie.jpg', 'POSTER', '/images/posters/', 8),
       ('banner_barbie.jpg', 'BANNER', '/images/banners/', 8),
       ('poster_avengers.jpg', 'POSTER', '/images/posters/', 9),
       ('banner_avengers.jpg', 'BANNER', '/images/banners/', 9),
       ('poster_fast_furious.jpg', 'POSTER', '/images/posters/', 10),
       ('banner_fast_furious.jpg', 'BANNER', '/images/banners/', 10),
       ('poster_frozen.jpg', 'POSTER', '/images/posters/', 11),
       ('banner_frozen.jpg', 'BANNER', '/images/banners/', 11),
       ('poster_interstellar.jpg', 'POSTER', '/images/posters/', 12),
       ('banner_interstellar.jpg', 'BANNER', '/images/banners/', 12),
       ('poster_conan.jpg', 'POSTER', '/images/posters/', 13),
       ('banner_conan.jpg', 'BANNER', '/images/banners/', 13),
       ('poster_aquaman.jpg', 'POSTER', '/images/posters/', 14),
       ('banner_aquaman.jpg', 'BANNER', '/images/banners/', 14),
       ('poster_parasite.jpg', 'POSTER', '/images/posters/', 15),
       ('banner_parasite.jpg', 'BANNER', '/images/banners/', 15);


-- Insert dữ liệu mẫu cho bảng KhachHang
INSERT INTO khach_hang
(ten_khach_hang, email, so_dien_thoai, ngay_sinh, gioi_tinh, trang_thai, diem_tich_luy, cccd, ngay_tao, ghi_chu)
VALUES ('Nguyễn Văn An', 'nguyenvanan@gmail.com', '0912345678', '1999-05-15', 'Nam', 'HOAT_DONG', 150, '012345678901',
        '2025-01-10', 'Khách hàng thân thiết'),
       ('Trần Thị Bình', 'tranthibinh@gmail.com', '0987654321', '2000-03-22', 'Nu', 'HOAT_DONG', 50, '012345678902',
        '2025-02-05', NULL),
       ('Lê Minh Châu', 'leminhchau@gmail.com', '0932145678', '1998-11-10', 'Nu', 'BI_CAM', 0, '012345678903',
        '2025-01-20', 'Vi phạm nội quy'),
       ('Phạm Quốc Đạt', 'phamquocdat@gmail.com', '0908765432', '2002-07-30', 'Nam', 'HOAT_DONG', 200, '012345678904',
        '2025-03-01', NULL),
       ('Hoàng Văn Sơn', 'hoangvanson@gmail.com', '0901122334', '2004-06-18', 'Nam', 'HOAT_DONG', 120, '012345678905',
        '2025-01-15', NULL),
       ('Lê Thị Hạnh', 'lethihanh@gmail.com', '0902233445', '1997-08-12', 'Nu', 'HOAT_DONG', 75, '012345678906',
        '2025-02-20', NULL),
       ('Phạm Minh Tuấn', 'phammanhtuan@gmail.com', '0903344556', '2000-10-22', 'Nam', 'HOAT_DONG', 200, '012345678907',
        '2025-02-28', NULL),
       ('Trần Thị Dung', 'tranthidung@gmail.com', '0904455667', '2005-01-15', 'Nu', 'BI_CAM', 0, '012345678908',
        '2025-01-25', 'Vi phạm nội quy'),
       ('Nguyễn Hải Nam', 'nguyenhainam@gmail.com', '0905566778', '1992-09-05', 'Nam', 'HOAT_DONG', 30, '012345678909',
        '2025-03-05', NULL),
       ('Vũ Thị Hoa', 'vuthihoa@gmail.com', '0906677889', '2003-12-25', 'Nu', 'HOAT_DONG', 180, '012345678910',
        '2025-02-12', NULL),
       ('Lý Văn Hùng', 'lyvanhung@gmail.com', '0907788990', '1998-04-10', 'Nam', 'KHONG_HOAT_DONG', 6, '012345678911',
        '2025-01-18', NULL),
       ('Ngô Bích Phương', 'ngobichphuong@gmail.com', '0908899001', '2001-03-08', 'Nu', 'HOAT_DONG', 50, '012345678912',
        '2025-03-08', NULL),
       ('Đặng Văn Hiếu', 'dangvanhieu@gmail.com', '0909900112', '1998-11-29', 'Nam', 'HOAT_DONG', 60, '012345678913',
        '2025-02-15', NULL),
       ('Tô Thị Trang', 'tothitrang@gmail.com', '0910011223', '2007-07-01', 'Nu', 'HOAT_DONG', 90, '012345678914',
        '2025-03-02', NULL),
       ('Trịnh Văn Khoa', 'trinhvankhoa@gmail.com', '0911122334', '2005-05-18', 'Nam', 'HOAT_DONG', 0, '012345678915',
        '2025-01-30', NULL);

INSERT INTO nhan_vien (ten_nhan_vien, email, so_dien_thoai, ngay_sinh, gioi_tinh, cccd, trang_thai,
                       ngay_vao_lam, chuc_vu, luong_co_ban, loai_hop_dong, ghi_chu, id_rap_chieu)
VALUES ('Nguyễn Thị Hồng', 'hongnguyen@betacinemas.com', '0911234567', '1990-04-12', 'Nu', '001199012345', 'HOAT_DONG',
        '2020-06-01', 'THU_NGAN', 8000000, 'CHINH_THUC', NULL, 1), -- Thu ngân: Bán vé tại quầy
    ('Trần Văn Hùng', 'hungtran@betacinemas.com', '0982345678', '1988-09-25', 'Nam', '001198809256', 'HOAT_DONG',
        '2019-03-15', 'SOAT_VE', 15000000, 'CHINH_THUC', NULL, 1), -- Soát vé: Kiểm tra vé, hướng dẫn khách
    ('Lê Thị Mai', 'maile@betacinemas.com', '0933456789', '1995-12-10', 'Nu', '001199512107', 'KHONG_HOAT_DONG',
        '2021-01-20', 'BAN_BAP_NUOC', 6000000, 'CHINH_THUC', 'Tạm nghỉ', 2), -- Nhân viên bán bắp nước
    ('Nguyễn Văn Nam', 'namnguyen@betacinemas.com', '0912233445', '1991-03-05', 'Nam', '001199103058', 'HOAT_DONG',
        '2022-01-01', 'THU_NGAN', 9000000, 'CHINH_THUC', NULL, 2), -- Thu ngân: Bán vé tại quầy
    ('Lê Thị Yến', 'yenle@betacinemas.com', '0913344556', '1990-06-12', 'Nu', '001199006129', 'HOAT_DONG',
        '2021-02-20', 'ONLINE_SUPPORT', 14000000, 'CHINH_THUC', NULL, 3), -- Nhân viên hỗ trợ chat/nhắn tin
    ('Phạm Văn Đức', 'ducpham@betacinemas.com', '0914455667', '1992-09-15', 'Nam', '001199209150', 'HOAT_DONG',
        '2020-07-30', 'SOAT_VE', 7000000, 'CHINH_THUC', NULL, 4), -- Soát vé: Kiểm tra vé, hướng dẫn khách
    ('Hoàng Mai Linh', 'linhhoang@betacinemas.com', '0915566778', '1995-12-10', 'Nu', '001199512101', 'HOAT_DONG',
        '2021-04-10', 'BAN_BAP_NUOC', 6500000, 'CHINH_THUC', NULL, 5), -- Nhân viên bán bắp nước
    ('Trần Văn Cường', 'cuongtran@betacinemas.com', '0916677889', '1989-08-23', 'Nam', '001198908232', 'HOAT_DONG',
        '2019-05-01', 'THU_NGAN', 12000000, 'CHINH_THUC', NULL, 6), -- Thu ngân: Bán vé tại quầy
    ('Võ Thị Hòa', 'hoavo@betacinemas.com', '0917788990', '1993-10-05', 'Nu', '001199310053', 'HOAT_DONG',
        '2022-08-15', 'ONLINE_SUPPORT', 7000000, 'CHINH_THUC', NULL, 7), -- Nhân viên hỗ trợ chat/nhắn tin
    ('Đặng Văn Tâm', 'tamdang@betacinemas.com', '0918899001', '1994-11-25', 'Nam', '001199411254', 'HOAT_DONG',
        '2020-03-01', 'THU_NGAN', 8000000, 'CHINH_THUC', NULL, 8), -- Thu ngân: Bán vé tại quầy
    ('Nguyễn Hữu Trí', 'tringuyen@betacinemas.com', '0919900112', '1996-01-19', 'Nam', '001199601195', 'HOAT_DONG',
        '2023-01-01', 'SOAT_VE', 6500000, 'CHINH_THUC', NULL, 8), -- Soát vé: Kiểm tra vé, hướng dẫn khách
    ('Phan Thị Loan', 'loanphan@betacinemas.com', '0920011223', '1995-07-07', 'Nu', '001199507076', 'HOAT_DONG',
        '2020-10-20', 'BAN_BAP_NUOC', 9000000, 'CHINH_THUC', NULL, 9), -- Nhân viên bán bắp nước
    ('Mai Văn Bình', 'binhmai@betacinemas.com', '0921122334', '1990-03-30', 'Nam', '001199003307', 'HOAT_DONG',
        '2018-12-01', 'ONLINE_SUPPORT', 16000000, 'CHINH_THUC', NULL, 10), -- Nhân viên hỗ trợ chat/nhắn tin
    ('Lưu Thị Ngọc', 'ngocluu@betacinemas.com', '0922233445', '1997-06-22', 'Nu', '001199706228', 'HOAT_DONG',
        '2022-06-15', 'THU_NGAN', 7000000, 'CHINH_THUC', NULL, 11), -- Thu ngân: Bán vé tại quầy
    ('Trần Minh Khang', 'khangtran@betacinemas.com', '0923344556', '1998-09-10', 'Nam', '001199809109', 'HOAT_DONG',
        '2023-02-01', 'THU_NGAN', 8000000, 'CHINH_THUC', NULL, 12), -- Thu ngân: Bán vé tại quầy
       ('Nguyễn Thị Lan', 'lannguyen@betacinemas.com', '0924455667', '1993-05-15', 'Nu', '001199305156', 'HOAT_DONG',
        '2021-08-01', 'SOAT_VE', 7000000, 'CHINH_THUC', NULL, 13), -- Soát vé: Kiểm tra vé, hướng dẫn khách
       ('Lê Văn Minh', 'minhle@betacinemas.com', '0925566778', '1991-11-20', 'Nam', '001199111207', 'HOAT_DONG',
        '2020-12-01', 'BAN_BAP_NUOC', 13000000, 'CHINH_THUC', NULL, 14), -- Nhân viên bán bắp nước
       ('Phạm Thị Hoa', 'hoapham@betacinemas.com', '0926677889', '1994-08-30', 'Nu', '001199408308', 'HOAT_DONG',
        '2022-03-01', 'ONLINE_SUPPORT', 8500000, 'CHINH_THUC', NULL, 15); -- Nhân viên hỗ trợ chat/nhắn tin

-- 6. Insert lại tai_khoan_nguoi_dung cho nhân viên
-- Ghi chú: id_khach_hang = NULL vì đây là tài khoản nhân viên, không phải khách hàng
INSERT INTO tai_khoan_nguoi_dung (ten_dang_nhap, mat_khau, lan_dang_nhap_cuoi, id_vai_tro, id_khach_hang, id_nhan_vien,
                                  trang_thai)
VALUES ('hongnguyen', 'Hong@Admin2025', '2025-05-25 09:00:00', 1, NULL, 1, 'HOAT_DONG'), -- Nguyễn Thị Hồng
       ('hungtran', 'Hung@Staff2025', '2025-05-25 08:45:00', 2, NULL, 2, 'HOAT_DONG'), -- Trần Văn Hùng
       ('maile', 'Mai@Staff2025', '2025-05-25 12:10:00', 2, NULL, 3, 'HOAT_DONG'), -- Lê Thị Mai
       ('namnguyen', 'Nam@Staff2025', '2025-05-25 12:20:00', 2, NULL, 4, 'HOAT_DONG'), -- Nguyễn Văn Nam
       ('yenle', 'Yen@Staff2025', '2025-05-25 12:30:00', 2, NULL, 5, 'HOAT_DONG'), -- Lê Thị Yến
       ('ducpham', 'Duc@Staff2025', '2025-05-25 12:40:00', 2, NULL, 6, 'HOAT_DONG'), -- Phạm Văn Đức
       ('linhhoang', 'Linh@Staff2025', '2025-05-25 12:50:00', 2, NULL, 7, 'HOAT_DONG'), -- Hoàng Mai Linh
       ('cuongtran', 'Cuong@Staff2025', '2025-05-25 13:00:00', 2, NULL, 8, 'HOAT_DONG'), -- Trần Văn Cường
       ('hoavo', 'Hoa@Staff2025', '2025-05-25 13:10:00', 2, NULL, 9, 'HOAT_DONG'), -- Võ Thị Hòa
       ('tamdang', 'Tam@Staff2025', '2025-05-25 13:20:00', 2, NULL, 10, 'HOAT_DONG'), -- Đặng Văn Tâm
       ('tringuyen', 'Tri@Staff2025', '2025-05-25 13:30:00', 2, NULL, 1, 'HOAT_DONG'), -- Nguyễn Hữu Trí
       ('loanphan', 'Loan@Staff2025', '2025-05-25 13:40:00', 2, NULL, 2, 'HOAT_DONG'), -- Phan Thị Loan
       ('binhmai', 'Binh@Staff2025', '2025-05-25 13:50:00', 2, NULL, 3, 'HOAT_DONG'), -- Mai Văn Bình
       ('ngocluu', 'Ngoc@Staff2025', '2025-05-25 14:00:00', 2, NULL, 4, 'HOAT_DONG'), -- Lưu Thị Ngọc
       ('khangtran', 'Khang@Staff2025', '2025-05-25 14:10:00', 2, NULL, 1, 'HOAT_DONG'), -- Trần Minh Khang
       ('lannguyen', 'Lan@Staff2025', '2025-05-25 14:20:00', 2, NULL, 2, 'HOAT_DONG'), -- Nguyễn Thị Lan
       ('minhle', 'Minh@Staff2025', '2025-05-25 14:30:00', 2, NULL, 3, 'HOAT_DONG'), -- Lê Văn Minh
       ('hoapham', 'Hoa@Staff2025', '2025-05-25 14:40:00', 2, NULL, 4, 'HOAT_DONG'), -- Phạm Thị Hoa

-- Tài khoản khách hàng
       ('nguyenvanan', 'An@Customer2025', '2025-05-25 10:00:00', 3, 1, NULL, 'HOAT_DONG'), -- Nguyễn Văn An
       ('tranthibinh', 'Binh@Customer2025', '2025-05-25 10:15:00', 3, 2, NULL, 'HOAT_DONG'), -- Trần Thị Bình
       ('phamquocdat', 'Dat@Customer2025', '2025-05-25 10:30:00', 3, 3, NULL, 'HOAT_DONG'), -- Phạm Quốc Đạt
       ('hoangvanson', 'Son@Customer2025', '2025-05-25 10:45:00', 3, 4, NULL, 'HOAT_DONG'), -- Hoàng Văn Sơn
       ('lethihanh', 'Hanh@Customer2025', '2025-05-25 11:00:00', 3, 5, NULL, 'HOAT_DONG'), -- Lê Thị Hạnh
       ('phammanhtuan', 'Tuan@Customer2025', '2025-05-25 11:15:00', 3, 6, NULL, 'HOAT_DONG'), -- Phạm Minh Tuấn
       ('nguyenhainam', 'Nam@Customer2025', '2025-05-25 11:30:00', 3, 7, NULL, 'HOAT_DONG'), -- Nguyễn Hải Nam
       ('vuthihoa', 'Hoa@Customer2025', '2025-05-25 11:45:00', 3, 8, NULL, 'HOAT_DONG'), -- Vũ Thị Hoa
       ('ngobichphuong', 'Phuong@Customer2025', '2025-05-25 12:00:00', 3, 9, NULL, 'HOAT_DONG'), -- Ngô Bích Phương
       ('dangvanhieu', 'Hieu@Customer2025', '2025-05-25 12:15:00', 3, 10, NULL, 'HOAT_DONG'), -- Đặng Văn Hiếu
       ('tothitrang', 'Trang@Customer2025', '2025-05-25 12:30:00', 3, 1, NULL, 'HOAT_DONG'), -- Tô Thị Trang
       ('trinhvankhoa', 'Khoa@Customer2025', '2025-05-25 12:45:00', 3, 2, NULL, 'HOAT_DONG'), -- Trịnh Văn Khoa
       ('lyvanhung', 'Hung@Customer2025', '2025-05-25 13:00:00', 3, 3, NULL, 'HOAT_DONG'), -- Lý Văn Hùng
       ('tranthidung', 'Dung@Customer2025', '2025-05-25 13:15:00', 3, 4, NULL, 'HOAT_DONG'), -- Trần Thị Dung
       ('leminhchau', 'Chau@Customer2025', '2025-05-25 13:30:00', 3, 1, NULL, 'HOAT_DONG'), -- Lê Minh Châu
       ('nguyenvannam', 'Nam@Customer2025', '2025-05-25 13:45:00', 3, 2, NULL, 'HOAT_DONG'); -- Nguyễn Văn Nam

-- Insert dữ liệu mẫu cho bảng Voucher
INSERT INTO voucher (ten_voucher, phan_tram_giam, muc_giam_toi_da, so_tien_giam, ngay_bat_dau, ngay_ket_thuc,
                     trang_thai, so_luong, dieu_kien_giam, ngay_tao)
VALUES ('GIAM20', 20.00, 50000.00, NULL, '2025-05-01', '2025-06-30', 'HOAT_DONG', 100, 'Áp dụng cho hóa đơn từ 200000',
        '2025-04-25'),
       ('GIAM50000', NULL, NULL, 50000.00, '2025-04-15', '2025-05-15', 'HET_HAN', 50, 'Áp dụng cho tất cả phim 2D',
        '2025-04-10'),
       ('GIAM10', 10.00, 30000.00, NULL, '2025-05-20', '2025-07-20', 'HOAT_DONG', 200, 'Áp dụng cho khách hàng mới',
        '2025-05-15'),
       ('SALE15', 15.00, 30000.00, NULL, '2025-05-01', '2025-07-01', 'HOAT_DONG', 150, 'Cho đơn từ 150K', '2025-04-20'),
       ('HOTDEAL', NULL, NULL, 40000.00, '2025-05-10', '2025-06-10', 'HOAT_DONG', 80, 'Tặng vé combo', '2025-05-01'),
       ('GIAM25', 25.00, 70000.00, NULL, '2025-05-05', '2025-06-30', 'HOAT_DONG', 100, 'Áp dụng khách VIP',
        '2025-04-25'),
       ('SUMMER50', NULL, NULL, 50000.00, '2025-05-15', '2025-07-15', 'HOAT_DONG', 120, 'Mùa hè sôi động',
        '2025-05-01'),
       ('NEWUSER', 20.00, 40000.00, NULL, '2025-01-01', '2025-12-31', 'HOAT_DONG', 999, 'Cho tài khoản mới',
        '2025-01-01'),
       ('FLASH10', 10.00, 20000.00, NULL, '2025-05-26', '2025-06-10', 'HOAT_DONG', 50, 'Trong 3 ngày', '2025-05-25'),
       ('WEEKEND', NULL, NULL, 30000.00, '2025-06-01', '2025-06-30', 'HOAT_DONG', 70, 'Cuối tuần', '2025-05-15'),
       ('BIRTHDAY20', 20.00, 50000.00, NULL, '2025-01-01', '2025-12-31', 'HOAT_DONG', 100, 'Áp dụng ngày sinh nhật',
        '2025-01-01'),
       ('LOVER50', NULL, NULL, 50000.00, '2025-02-14', '2025-02-15', 'HET_HAN', 30, 'Ngày Valentine', '2025-02-01'),
       ('KHUYENMAI30', 30.00, 60000.00, NULL, '2025-04-01', '2025-05-01', 'HET_HAN', 200, 'Hết tháng 4', '2025-03-20'),
       ('CUOITUAN', NULL, NULL, 35000.00, '2025-06-01', '2025-06-15', 'HOAT_DONG', 90, 'Vé cuối tuần', '2025-05-26'),
       ('VEVIP100', NULL, NULL, 100000.00, '2025-05-25', '2025-05-31', 'HOAT_DONG', 10, 'Chỉ VIP mới nhận',
        '2025-05-25');

-- Insert dữ liệu mẫu cho bảng KhachHang_Voucher
DELETE FROM khach_hang_voucher;
INSERT INTO khach_hang_voucher (id_khach_hang, id_voucher, ngay_nhan)
VALUES (1, 1, '2025-05-01'),
       (2, 1, '2025-05-02'),
       (15, 3, '2025-05-20'),
       (4, 3, '2025-05-21'),
       (3, 4, '2025-05-20'),
       (5, 5, '2025-05-21'),
       (6, 6, '2025-05-22'),
       (7, 7, '2025-05-22'),
       (8, 8, '2025-05-22'),
       (9, 9, '2025-02-14'),
       (24, 10, '2025-04-01'),
       (25, 1, '2025-06-01'),
       (2, 2, '2025-05-25'),
       (4, 3, '2025-05-25'),
       (15, 4, '2025-05-25');

-- Insert cho bảng HoaDon
INSERT INTO hoa_don (ten_hoa_don, tong_tien, tien_giam, ngay_dat, loai_hoa_don, so_dien_thoai, ten_khach_hang,
                     trang_thai, id_khach_hang, id_nhan_vien, id_voucher, phuong_thuc_thanh_toan, trang_thai_thanh_toan)
VALUES ('HD001', 180000.00, 36000.00, '2025-01-15', 'Online', '0912345678', 'Nguyễn Văn An', 'DA_THANH_TOAN', 1, NULL,
        1, 'VNPAY', 'HOAN_THANH'), -- Hóa đơn online cần khách hàng
       ('HD002', 150000.00, 0.00, '2025-01-20', 'Tai_Quay', '0987654321', 'Trần Thị Bình', 'CHO_THANH_TOAN', NULL, 2,
        NULL, 'TIEN_MAT', 'CHO_THANH_TOAN'), -- Hóa đơn tại quầy cần nhân viên
       ('HD003', 250000.00, 25000.00, '2025-02-05', 'Online', '0908765432', 'Phạm Quốc Đạt', 'DA_THANH_TOAN', 3, NULL,
        3, 'MOMO', 'HOAN_THANH'), -- Hóa đơn online
       ('HD004', 200000, 40000, '2025-02-12', 'Online', '0901122334', 'Hoàng Văn Sơn', 'DA_THANH_TOAN', 4, NULL, 4, 'VNPAY', 'HOAN_THANH'), -- Hóa đơn online
       ('HD005', 250000, 50000, '2025-02-18', 'Tai_Quay', '0902233445', 'Lê Thị Hạnh', 'DA_THANH_TOAN', NULL, 4, 5, 'TIEN_MAT', 'HOAN_THANH'), -- Hóa đơn tại quầy
       ('HD006', 180000, 18000, '2025-03-03', 'Online', '0903344556', 'Phạm Minh Tuấn', 'CHO_THANH_TOAN', 6, NULL, 6, 'VNPAY', 'CHO_THANH_TOAN'), -- Hóa đơn online
       ('HD007', 150000, 0, '2025-03-10', 'Tai_Quay', '0904455667', 'Trần Thị Dung', 'DA_THANH_TOAN', NULL, 5, NULL, 'TIEN_MAT', 'HOAN_THANH'), -- Hóa đơn tại quầy
       ('HD008', 230000, 46000, '2025-03-15', 'Online', '0905566778', 'Nguyễn Hải Nam', 'DA_THANH_TOAN', 8, NULL, 7, 'MOMO', 'HOAN_THANH'), -- Hóa đơn online
       ('HD009', 190000, 38000, '2025-03-22', 'Online', '0906677889', 'Vũ Thị Hoa', 'DA_THANH_TOAN', 9, NULL, 8, 'VNPAY', 'HOAN_THANH'), -- Hóa đơn online
       ('HD010', 100000, 0, '2025-04-01', 'Tai_Quay', '0907788990', 'Lý Văn Hùng', 'CHO_THANH_TOAN', NULL, 6, NULL, 'TIEN_MAT', 'CHO_THANH_TOAN'), -- Hóa đơn tại quầy
       ('HD011', 210000, 21000, '2025-04-08', 'Online', '0908899001', 'Ngô Bích Phương', 'DA_THANH_TOAN', 1, NULL, 9, 'VNPAY', 'HOAN_THANH'), -- Hóa đơn online
       ('HD012', 250000, 25000, '2025-04-15', 'Tai_Quay', '0909900112', 'Đặng Văn Hiếu', 'DA_THANH_TOAN', NULL, 7, 10, 'TIEN_MAT', 'HOAN_THANH'), -- Hóa đơn tại quầy
       ('HD013', 170000, 0, '2025-04-20', 'Online', '0910011223', 'Tô Thị Trang', 'DA_THANH_TOAN', 3, NULL, NULL, 'MOMO', 'HOAN_THANH'), -- Hóa đơn online
       ('HD014', 300000, 60000, '2025-05-01', 'Tai_Quay', '0911122334', 'Trịnh Văn Khoa', 'DA_THANH_TOAN', NULL, 8, 1, 'TIEN_MAT', 'HOAN_THANH'), -- Hóa đơn tại quầy
       ('HD015', 220000, 44000, '2025-05-10', 'Online', '0912233445', 'Nguyễn Văn Nam', 'DA_THANH_TOAN', 6, NULL, 2, 'VNPAY', 'HOAN_THANH'); -- Hóa đơn online

-- Insert dữ liệu cho hệ thống khuyến mãi
-- 1. Chiến dịch khuyến mãi
INSERT INTO chien_dich_khuyen_mai (ten_chien_dich, mo_ta, ngay_bat_dau, ngay_ket_thuc, trang_thai) VALUES
('Khuyến mãi Quốc Khánh', 'Giảm giá vé nhân dịp 2/9', '2025-09-01', '2025-09-10', 'HOAT_DONG'),
('Khuyến mãi Sinh viên', 'Ưu đãi dành cho sinh viên', '2025-09-01', '2025-12-31', 'HOAT_DONG'),
('Khuyến mãi Mùa Hè', 'Giảm giá vé mùa hè', '2025-06-01', '2025-08-31', 'HOAT_DONG'),
('Khuyến mãi Valentine', 'Ưu đãi cho cặp đôi', '2025-02-14', '2025-02-15', 'HET_HAN'),
('Khuyến mãi Black Friday', 'Siêu giảm giá Black Friday', '2025-11-24', '2025-11-30', 'CHUA_AP_DUNG');

-- 2. Khuyến mãi
INSERT INTO khuyen_mai (id_chien_dich, loai_khuyen_mai, gia_tri, mo_ta, trang_thai, so_luong_toi_da, so_luong_da_su_dung) VALUES
(1, 'PHAN_TRAM', 20.00, 'Giảm 20% cho tất cả vé trong dịp 2/9', 'HOAT_DONG', 1000, 150),
(2, 'TIEN_MAT', 15000.00, 'Giảm 15k cho sinh viên khi mua vé', 'HOAT_DONG', 500, 75),
(3, 'PHAN_TRAM', 15.00, 'Giảm 15% cho vé mùa hè', 'HOAT_DONG', 2000, 300),
(4, 'TIEN_MAT', 25000.00, 'Giảm 25k cho cặp đôi ngày Valentine', 'HET_HAN', 100, 100),
(5, 'PHAN_TRAM', 30.00, 'Siêu giảm giá 30% Black Friday', 'CHUA_AP_DUNG', 5000, 0);

-- 3. Đối tượng áp dụng
INSERT INTO khuyen_mai_doi_tuong (id_khuyen_mai, doi_tuong) VALUES
(1, 'TRE_EM'),
(2, 'SINH_VIEN'),
(3, 'TRE_EM'),
(4, 'VIP'),
(5, 'NGUOI_CAO_TUOI');

-- 4. Lịch sử sử dụng khuyến mãi
INSERT INTO lich_su_khuyen_mai (id_khuyen_mai, id_ve_phim, id_khach_hang, so_tien_giam) VALUES
(1, 1, 1, 18000.00),
(1, 2, 1, 18000.00),
(2, 3, 4, 15000.00),
(3, 4, 5, 13500.00),
(3, 5, 6, 12000.00),
(4, 6, 7, 25000.00),
(1, 7, 8, 19000.00),
(2, 8, 9, 15000.00),
(3, 9, 10, 15000.00),
(1, 10, 1, 36000.00);

-- Insert dữ liệu cho hệ thống review nâng cao
-- 1. Review Tags
INSERT INTO review_tags (id_danh_gia, ten_tag, mau_sac, so_luot_su_dung) VALUES
(1, 'Tuyệt vời', '#4CAF50', 150),
(1, 'Hài lòng', '#2196F3', 120),
(1, 'Cảm động', '#FF9800', 80),
(1, 'Hài hước', '#9C27B0', 60),
(1, 'Ý nghĩa', '#F44336', 90),
(2, 'Kịch tính', '#E91E63', 200),
(2, 'Hành động', '#795548', 180),
(3, 'Hoạt hình', '#FFC107', 120),
(3, 'Gia đình', '#4CAF50', 100),
(4, 'Tâm lý', '#607D8B', 90);

-- 2. User Badges
INSERT INTO user_badges (id_khach_hang, ten_badge, mo_ta, icon_url, loai_badge, diem_cong, ngay_nhan) VALUES
(1, 'Movie Ticket', 'Đã xem nhiều phim', '/icons/movie-ticket.png', 'ACHIEVEMENT', 10, '2025-01-15 10:00:00'),
(1, 'Traditional Hat', 'Người dùng truyền thống', '/icons/hat.png', 'REWARD', 5, '2025-01-20 14:30:00'),
(1, 'Gift Box', 'Người dùng VIP', '/icons/gift.png', 'SPECIAL', 6, '2025-02-01 09:15:00'),
(2, 'Movie Ticket', 'Đã xem nhiều phim', '/icons/movie-ticket.png', 'ACHIEVEMENT', 10, '2025-01-18 16:45:00'),
(3, 'Traditional Hat', 'Người dùng truyền thống', '/icons/hat.png', 'REWARD', 5, '2025-01-25 11:20:00'),
(4, 'Gift Box', 'Người dùng VIP', '/icons/gift.png', 'SPECIAL', 6, '2025-02-05 13:10:00'),
(5, 'Movie Ticket', 'Đã xem nhiều phim', '/icons/movie-ticket.png', 'ACHIEVEMENT', 10, '2025-01-30 15:30:00');

-- 3. AI Summaries
INSERT INTO ai_summaries (id_phim, noi_dung_tong_hop, danh_gia_tong_the, danh_gia_thong_diep, danh_gia_kich_ban, danh_gia_cam_xuc, so_luot_thich, so_luot_khong_thich) VALUES
(1, 'Khán giả đánh giá bộ phim này là một tuyệt phẩm với thông điệp sâu sắc về chiến tranh và hòa bình. Kịch bản được đánh giá cao với 9.9/10 điểm. 95.2% khán giả đánh giá tích cực.', 9.9, 8.7, 8.0, 9.5, 2400, 120),
(2, 'Phim hành động kịch tính với nhiều tình tiết bất ngờ. Diễn xuất xuất sắc và kỹ xảo đỉnh cao. 88.5% khán giả hài lòng với bộ phim này.', 8.5, 7.8, 9.2, 8.0, 1800, 200),
(3, 'Bộ phim lịch sử cảm động về Hà Nội thời kháng chiến. Thông điệp ý nghĩa và diễn xuất chân thực. 92.3% khán giả đánh giá tích cực.', 9.2, 9.5, 8.8, 9.0, 2100, 150),
(4, 'Bản live-action của phim hoạt hình nổi tiếng. Hình ảnh đẹp mắt và âm nhạc hay. Phù hợp cho gia đình. 85.7% khán giả hài lòng.', 8.7, 8.0, 8.5, 8.9, 1600, 180),
(5, 'Câu chuyện về Joker - phản anh hùng. Diễn xuất xuất sắc của Joaquin Phoenix. 90.1% khán giả đánh giá cao.', 9.1, 9.3, 8.9, 9.2, 2200, 100);

-- 4. Review Media
INSERT INTO review_media (id_danh_gia, url_media, loai_media, mo_ta, thoi_luong_video, kich_thuoc_file, duoi_file) VALUES
(1, '/uploads/reviews/image_1.jpg', 'IMAGE', 'Ảnh chụp màn hình phim', NULL, 2048000, '.jpg'),
(1, '/uploads/reviews/video_1.mp4', 'VIDEO', 'Video review phim', 120, 15728640, '.mp4'),
(2, '/uploads/reviews/image_2.jpg', 'IMAGE', 'Poster phim', NULL, 1536000, '.jpg'),
(3, '/uploads/reviews/image_3.jpg', 'IMAGE', 'Cảnh phim đẹp', NULL, 2560000, '.jpg'),
(4, '/uploads/reviews/video_2.mp4', 'VIDEO', 'Trailer review', 60, 8388608, '.mp4'),
(5, '/uploads/reviews/image_4.jpg', 'IMAGE', 'Ảnh diễn viên', NULL, 1280000, '.jpg');

-- Insert dữ liệu cho hệ thống điểm thưởng
-- 1. Quy tắc điểm thưởng
INSERT INTO quy_tac_diem_thuong (ten_quy_tac, mo_ta, loai_hanh_dong, dieu_kien, so_diem) VALUES
('Viết Review', 'Điểm thưởng cho việc viết đánh giá phim', 'VIET_REVIEW', 'Viết review cho phim', 10),
('Review có Video', 'Điểm thưởng thêm cho review có video', 'VIET_REVIEW_VIDEO', 'Review có kèm video', 20),
('Xem Phim', 'Điểm thưởng cho việc xem phim', 'XEM_PHIM', 'Mua vé và xem phim', 5),
('Review được thích', 'Điểm thưởng khi review được nhiều người thích', 'REVIEW_DUOC_THICH', 'Review có nhiều lượt thích', 5),
('Đăng ký tài khoản', 'Điểm thưởng cho khách hàng mới', 'DANG_KY_TAI_KHOAN', 'Đăng ký tài khoản lần đầu', 5),
('Mua vé lần đầu', 'Điểm thưởng cho lần mua vé đầu tiên', 'MUA_VE_LAN_DAU', 'Mua vé lần đầu tiên', 20),
('Mua combo', 'Điểm thưởng khi mua combo bắp nước', 'MUA_COMBO', 'Mua combo bắp nước', 15),
('Sinh nhật', 'Điểm thưởng đặc biệt trong ngày sinh nhật', 'SINH_NHAT', 'Điểm thưởng sinh nhật', 100);

-- 2. Lịch sử điểm thưởng mẫu
INSERT INTO lich_su_diem_thuong (id_khach_hang, loai_hanh_dong, so_diem, mo_ta, id_tham_chieu) VALUES
(1, 'DANG_KY_TAI_KHOAN', 50, 'Đăng ký tài khoản lần đầu', NULL),
(1, 'MUA_VE_LAN_DAU', 6, 'Mua vé lần đầu tiên', 1),
(1, 'VIET_REVIEW', 10, 'Viết review', 1),
(1, 'XEM_PHIM', 5, 'Xem phim', 1),
(1, 'MUA_COMBO', 1, 'Mua combo bắp nước', 1),
(2, 'DANG_KY_TAI_KHOAN', 50, 'Đăng ký tài khoản lần đầu', NULL),
(2, 'MUA_VE_LAN_DAU', 6, 'Mua vé lần đầu tiên', 2),
(2, 'VIET_REVIEW', 10, 'Viết review', 2),
(2, 'XEM_PHIM', 5, 'Xem phim', 2),
(3, 'DANG_KY_TAI_KHOAN', 50, 'Đăng ký tài khoản lần đầu', NULL),
(3, 'MUA_VE_LAN_DAU', 6, 'Mua vé lần đầu tiên', 3),
(3, 'VIET_REVIEW', 10, 'Viết review', 3),
(3, 'XEM_PHIM', 5, 'Xem phim', 3),
(4, 'DANG_KY_TAI_KHOAN', 50, 'Đăng ký tài khoản lần đầu', NULL),
(4, 'MUA_VE_LAN_DAU', 6, 'Mua vé lần đầu tiên', 4),
(4, 'VIET_REVIEW', 10, 'Viết review', 4),
(4, 'XEM_PHIM', 5, 'Xem phim', 4),
(5, 'DANG_KY_TAI_KHOAN', 50, 'Đăng ký tài khoản lần đầu', NULL),
(5, 'MUA_VE_LAN_DAU', 6, 'Mua vé lần đầu tiên', 5),
(5, 'VIET_REVIEW', 10, 'Viết review', 5),
(5, 'XEM_PHIM', 5, 'Xem phim', 5);

-- Insert dữ liệu cho hệ thống chat
-- Tạo phòng chat cho tất cả khách hàng có sẵn
INSERT INTO phong_chat (ma_phong_chat, ten_phong_chat, loai_phong_chat, id_khach_hang, trang_thai, muc_do_uu_tien, nhan_dan) 
SELECT 
    'PHONG_' || LPAD(k.id_khach_hang::text, 8, '0') as ma_phong_chat,
    'Hỗ trợ khách hàng - ' || COALESCE(k.ten_khach_hang, 'Khách hàng ' || k.id_khach_hang) as ten_phong_chat,
    'HO_TRO_KHACH_HANG' as loai_phong_chat,
    k.id_khach_hang as id_khach_hang,
    CASE 
        WHEN k.id_khach_hang % 3 = 0 THEN 'DONG'
        WHEN k.id_khach_hang % 3 = 1 THEN 'MO'
        ELSE 'CHO_XU_LY'
    END as trang_thai,
    CASE 
        WHEN k.id_khach_hang % 4 = 0 THEN 'KHAN_CAP'
        WHEN k.id_khach_hang % 4 = 1 THEN 'CAO'
        WHEN k.id_khach_hang % 4 = 2 THEN 'BINH_THUONG'
        ELSE 'THAP'
    END as muc_do_uu_tien,
    CASE 
        WHEN k.id_khach_hang % 5 = 0 THEN 'thanh_toan'
        WHEN k.id_khach_hang % 5 = 1 THEN 'ky_thuat'
        WHEN k.id_khach_hang % 5 = 2 THEN 'dat_ve'
        WHEN k.id_khach_hang % 5 = 3 THEN 'hoa_don'
        ELSE 'chung'
    END as nhan_dan
FROM khach_hang k 
WHERE k.id_khach_hang IS NOT NULL
ON CONFLICT (ma_phong_chat) DO NOTHING;

-- Tạo tin nhắn mẫu cho một số phòng chat (5 phòng đầu tiên)
-- Tin nhắn chào mừng cho tất cả phòng chat
INSERT INTO tin_nhan_chat (ma_phong_chat, ten_nguoi_gui, loai_nguoi_gui, noi_dung_tin_nhan, loai_tin_nhan, da_doc) 
SELECT 
    pc.ma_phong_chat,
    'Hệ thống',
    'HE_THONG',
    'Chào mừng bạn đến với hệ thống hỗ trợ khách hàng! Chúng tôi sẽ phản hồi trong thời gian sớm nhất.',
    'HE_THONG',
    true
FROM phong_chat pc
WHERE pc.loai_phong_chat = 'HO_TRO_KHACH_HANG'
LIMIT 5;

-- Tin nhắn từ khách hàng cho 3 phòng đầu tiên
INSERT INTO tin_nhan_chat (ma_phong_chat, ten_nguoi_gui, loai_nguoi_gui, noi_dung_tin_nhan, loai_tin_nhan, da_doc) 
SELECT 
    pc.ma_phong_chat,
    'Khách hàng',
    'KHACH_HANG',
    CASE 
        WHEN ROW_NUMBER() OVER (ORDER BY pc.ma_phong_chat) = 1 THEN 'Xin chào, tôi muốn hỏi về cách đặt vé phim online. Có thể hướng dẫn tôi không?'
        WHEN ROW_NUMBER() OVER (ORDER BY pc.ma_phong_chat) = 2 THEN 'Tôi gặp lỗi khi thanh toán online. Hệ thống báo "Giao dịch thất bại" nhưng tiền vẫn bị trừ.'
        WHEN ROW_NUMBER() OVER (ORDER BY pc.ma_phong_chat) = 3 THEN 'Tôi muốn hủy vé đã đặt cho suất chiếu ngày mai. Có được không?'
        ELSE 'Tôi cần hỗ trợ về dịch vụ.'
    END,
    'VAN_BAN',
    CASE 
        WHEN ROW_NUMBER() OVER (ORDER BY pc.ma_phong_chat) <= 2 THEN true
        ELSE false
    END
FROM phong_chat pc
WHERE pc.loai_phong_chat = 'HO_TRO_KHACH_HANG'
LIMIT 3;

-- Tin nhắn phản hồi từ nhân viên cho 2 phòng đầu tiên (sử dụng tên nhân viên có chức vụ ONLINE_SUPPORT)
INSERT INTO tin_nhan_chat (ma_phong_chat, ten_nguoi_gui, loai_nguoi_gui, noi_dung_tin_nhan, loai_tin_nhan, da_doc) 
SELECT 
    pc.ma_phong_chat,
    CASE 
        WHEN ROW_NUMBER() OVER (ORDER BY pc.ma_phong_chat) = 1 THEN 'Lê Thị Yến'
        ELSE 'Võ Thị Hòa'
    END,
    'NHAN_VIEN',
    CASE 
        WHEN ROW_NUMBER() OVER (ORDER BY pc.ma_phong_chat) = 1 THEN 'Chào bạn! Tôi sẽ hướng dẫn bạn cách đặt vé phim online. Bạn có thể làm theo các bước sau: 1. Chọn rạp chiếu, 2. Chọn phim và suất chiếu, 3. Chọn ghế, 4. Thanh toán.'
        ELSE 'Chào bạn! Tôi rất tiếc về sự cố này. Để tôi kiểm tra thông tin giao dịch của bạn. Bạn có thể cung cấp mã giao dịch không?'
    END,
    'VAN_BAN',
    false
FROM phong_chat pc
WHERE pc.loai_phong_chat = 'HO_TRO_KHACH_HANG'
LIMIT 2;

-- Cập nhật thời gian tin nhắn cuối
UPDATE phong_chat SET thoi_gian_tin_nhan_cuoi = (
    SELECT MAX(thoi_gian_tao) FROM tin_nhan_chat WHERE ma_phong_chat = phong_chat.ma_phong_chat
);

-- Insert cho bảng ThanhToan
INSERT INTO thanh_toan (id_hoa_don, phuong_thuc_thanh_toan, ngay_thanh_toan, so_tien, trang_thai)
VALUES (1, 'VNPAY', '2025-05-24', 144000.00, 'HOAN_THANH'),
       (3, 'Tiền mặt', '2025-05-25', 225000.00, 'HOAN_THANH'),
       (4, 'VNPAY', '2025-05-22', 160000, 'HOAN_THANH'),
       (5, 'Tiền mặt', '2025-05-23',
        200000, 'HOAN_THANH'),
       (7, 'CHUYEN_KHOAN', '2025-05-25', 150000, 'HOAN_THANH'),
       (8, 'VNPAY', '2025-05-25', 184000, 'HOAN_THANH'),
       (9, 'Tiền mặt', '2025-05-25', 152000, 'HOAN_THANH'),
       (11, 'VNPAY', '2025-05-25', 189000, 'HOAN_THANH'),
       (12, 'VNPAY', '2025-05-25', 225000, 'HOAN_THANH'),
       (13, 'VNPAY', '2025-05-25', 170000, 'HOAN_THANH'),
       (14, 'VNPAY', '2025-05-25', 240000, 'HOAN_THANH'),
       (15, 'VNPAY', '2025-05-25', 176000, 'HOAN_THANH'),
       (6, 'VNPAY', '2025-05-24', 162000, 'HOAN_THANH'),
       (10, 'Tiền mặt', '2025-05-25', 100000, 'HOAN_THANH');

-- Insert cho bảng GheNgoi
INSERT INTO ghe_ngoi (hang_ghe, so_ghe, id_phong_chieu, trang_thai, loai_ghe, gia_ghe_co_ban)
VALUES
    ('A', '1', 1, 'CON_TRONG', 'Thuong', 50000.00),
    ('A', '2', 1, 'DA_DAT', 'Thuong', 50000.00),
    ('B', '1', 2, 'CON_TRONG', 'VIP', 80000.00),
    ('C', '1', 3, 'DANG_SU_DUNG', 'GheDoi', 120000.00),
    ('A', '1', 4, 'CON_TRONG', 'Thuong', 50000.00),
    ('B', '2', 1, 'CON_TRONG', 'VIP', 80000.00),
    ('C', '3', 2, 'DA_DAT', 'GheDoi', 120000.00),
    ('D', '4', 3, 'DANG_SU_DUNG', 'VIP', 80000.00),
    ('E', '5', 4, 'CON_TRONG', 'Thuong', 50000.00),
    ('F', '6', 5, 'CON_TRONG', 'Thuong', 50000.00),
    ('A', '3', 6, 'CON_TRONG', 'VIP', 80000.00),
    ('B', '4', 7, 'DANG_SU_DUNG', 'GheDoi', 120000.00),
    ('C', '5', 8, 'CON_TRONG', 'Thuong', 50000.00),
    ('D', '6', 9, 'DA_DAT', 'VIP', 80000.00),
    ('E', '7', 10, 'CON_TRONG', 'Thuong', 50000.00);

--Suất chiếu
INSERT INTO suat_chieu (ten_suat_chieu, ngay_chieu, thoi_gian_bat_dau, thoi_gian_ket_thuc, trang_thai,
                        id_phim, id_phong_chieu, so_ghe_con_trong, tong_so_ghe)
VALUES
    ('Suất 1: Nhà Bà Nữ', '2025-06-25', '14:00:00', '16:00:00', 'DANG_CHIEU', 1, 1, 60, 80),
    ('Suất 2: Lật Mặt 6', '2025-06-25', '19:00:00', '21:17:00', 'DA_LEN_LICH', 2, 2, 70, 100),
    ('Suất 3: Đào, Phở và Piano', '2025-06-26', '10:00:00', '11:30:00', 'DA_LEN_LICH', 4, 4, 65, 90),
    ('Suất 4: Joker', '2025-06-25', '13:00:00', '15:00:00', 'DA_LEN_LICH', 9, 5, 75, 120),
    ('Suất 5: Barbie', '2025-06-25', '10:00:00', '11:54:00', 'DA_LEN_LICH', 4, 6, 55, 80),
    ('Suất 6: Frozen II', '2025-06-26', '09:00:00', '10:43:00', 'DA_LEN_LICH', 6, 7, 60, 85),
    ('Suất 7: Interstellar', '2025-06-26', '15:00:00', '17:49:00', 'DA_LEN_LICH', 2, 8, 80, 120),
    ('Suất 8: Conan 24', '2025-06-26', '18:00:00', '19:50:00', 'DA_LEN_LICH', 3, 9, 65, 90),
    ('Suất 9: Lion King', '2025-06-26', '14:00:00', '15:58:00', 'DA_LEN_LICH', 8, 10, 70, 100),
    ('Suất 10: Fast9', '2025-06-27', '20:00:00', '22:25:00', 'DA_LEN_LICH', 5, 1, 75, 110),
    ('Suất 11: Aquaman', '2025-06-27', '13:00:00', '15:23:00', 'DA_LEN_LICH', 1, 2, 70, 100),
    ('Suất 12: Joker', '2025-06-27', '17:00:00', '19:00:00', 'DA_LEN_LICH', 9, 3, 65, 95),
    ('Suất 13: Minions', '2025-06-27', '11:00:00', '12:30:00', 'DA_LEN_LICH', 10, 4, 60, 85),
    ('Suất 14: 1917', '2025-06-27', '21:00:00', '22:59:00', 'DA_LEN_LICH', 1, 1, 80, 120),
    ('Suất 15: Parasite', '2025-06-28', '10:00:00', '12:12:00', 'DA_LEN_LICH', 7, 1, 70, 100);


-- Insert dữ liệu mẫu cho bảng VePhim
INSERT INTO ve_phim (gia_ve, ngay_dat, id_suat_chieu, id_khach_hang, id_ghe_ngoi, id_hoa_don, id_phim, id_nhan_vien,
                     id_phong_chieu, trang_thai, trang_thai_thanh_toan)
VALUES (90000.00, '2025-05-24', 1, 1, 2, 1, 1, NULL, 1, 'DA_BAN', 'HOAN_THANH'), -- Vé online
       (90000.00, '2025-05-24', 1, 1, 1, 1, 1, 1, 1, 'DA_BAN', 'HOAN_THANH'), -- Vé tại quầy
       (150000.00, '2025-05-25', 2, 4, 3, 3, 2, 2, 2, 'DA_DAT', 'CHO_THANH_TOAN'), -- Vé tại quầy
       (90000, '2025-05-25', 4, 5, 6, 4, 4, NULL, 4, 'DA_BAN', 'HOAN_THANH'), -- Vé online
       (80000, '2025-05-25', 5, 6, 7, 5, 4, 5, 6, 'DA_BAN', 'HOAN_THANH'),
       (70000, '2025-05-25', 6, 7, 8, 6, 6, 6, 7, 'DA_DAT', 'CHO_THANH_TOAN'),
       (95000, '2025-05-25', 7, 8, 9, 7, 2, 7, 8, 'DA_BAN', 'HOAN_THANH'),
       (85000, '2025-05-25', 8, 9, 10, 8, 3, 8, 9, 'DA_BAN', 'HOAN_THANH'),
       (100000, '2025-05-25', 9, 10, 1, 9, 8, 9, 10, 'DA_BAN', 'HOAN_THANH'),
       (120000, '2025-05-25', 10, 1, 2, 10, 5, 10, 1, 'DA_BAN', 'HOAN_THANH'),
       (110000, '2025-05-25', 1, 6, 3, 1, 1, 1, 2, 'DA_BAN', 'HOAN_THANH'),
       (105000, '2025-05-25', 2, 7, 4, 2, 9, 2, 3, 'DA_BAN', 'HOAN_THANH'),
       (75000, '2025-05-25', 3, 8, 1, 3, 10, 3, 4, 'DA_BAN', 'HOAN_THANH'),
       (115000, '2025-05-25', 4, 9, 5, 4, 1, 4, 1, 'DA_BAN', 'HOAN_THANH'),
       (99000, '2025-05-25', 1, 10, 1, 1, 7, 1, 1, 'DA_BAN', 'HOAN_THANH');

-- bảng Combo Ăn Uống
INSERT INTO combo_an_uong (ten_combo, mo_ta, gia_combo, trang_thai)
VALUES
    ('Combo A: Bắp + Nước', 'Bắp rang bơ + Nước ngọt 330ml', 50000.00, 'HOAT_DONG'),
    ('Combo B: Bắp + Nước + Snack', 'Bắp rang bơ + Nước ngọt + Snack khoai tây', 80000.00, 'HOAT_DONG'),
    ('Combo VIP: Bắp + Nước + Snack + Kem', 'Bắp rang bơ + Nước ngọt + Snack + Kem ốc quế', 120000.00, 'HOAT_DONG'),
    ('Combo Gia Đình', '2 Bắp + 2 Nước + 1 Snack lớn', 150000.00, 'HOAT_DONG'),
    ('Combo Đôi', '2 Bắp + 2 Nước', 90000.00, 'HOAT_DONG'),
    ('Combo Trẻ Em', 'Bắp nhỏ + Nước ép trái cây + Kẹo mút', 45000.00, 'HOAT_DONG'),
    ('Combo Sinh Viên', 'Bắp + Nước coca', 65000.00, 'HOAT_DONG'),
    ('Combo Premium', 'Bắp lớn + Nước ngọt + Snack + Kem', 180000.00, 'HOAT_DONG'),
    ('Combo Nhóm 4 Người', '4 Bắp + 4 Nước + 2 Snack lớn + 1 Kem', 280000.00, 'HOAT_DONG'),
    ('Combo Mùa Hè', 'Bắp + Nước dừa + Kem dừa + Bánh dừa', 160000.00, 'HOAT_DONG'),
    ('Combo Valentine', '2 Bắp + 2 Nước + 1 Bánh kem nhỏ + 1 Bó hoa nhỏ', 200000.00, 'HOAT_DONG'),
    ('Combo Vegetarian', 'Bắp không bơ + Nước ép  + Hạt hướng dương', 85000.00, 'HOAT_DONG');

-- Insert bảng Hóa Đơn Combo
INSERT INTO hoa_don_combo (id_hoa_don, id_combo, so_luong, gia_combo)
VALUES
    (1, 1, 2, 50000.00),      -- HD001: 2 combo A
    (3, 2, 1, 80000.00),      -- HD003: 1 combo B
    (5, 3, 1, 120000.00),     -- HD005: 1 combo VIP
    (11, 4, 1, 150000.00),    -- HD011: 1 combo gia đình
    (14, 5, 1, 90000.00),     -- HD014: 1 combo đôi
    (2, 6, 1, 45000.00),      -- HD002: 1 combo trẻ em
    (6, 7, 1, 65000.00),      -- HD006: 1 combo sinh viên
    (7, 8, 1, 180000.00),     -- HD007: 1 combo premium
    (10, 9, 1, 280000.00),    -- HD010: 1 combo nhóm 4 người
    (5, 1, 1, 160000.00),    -- HD005: thêm 1 combo mùa hè
    (8, 2, 1, 200000.00),    -- HD008: thêm 1 combo valentine
    (2, 5, 1, 85000.00);   -- HD002: thêm 1 combo vegetarian

-- Insert bảng Đánh Giá Phim
INSERT INTO danh_gia_phim (
    id_phim, id_khach_hang, so_sao, noi_dung_danh_gia, trang_thai,
    tieu_de_danh_gia,
    co_anh_kem_theo, so_luot_thich, so_luot_phan_hoi, da_xem_phim, ngay_xem_phim,
    rap_chieu, loai_ve, gia_ve
) VALUES
      (1, 1, 5, 'Phim rất hay, diễn xuất xuất sắc!', 'HOAT_DONG',
       'Phim hài hước gia đình xuất sắc',
       true, 1, 3, true, '2025-06-20 20:00:00',
       'Beta Cinemas Xuân Thủy', '2D', 50000.00),

      (2, 4, 5, 'Hành động kịch tính, đáng xem!', 'HOAT_DONG',
       'Hành động Việt Nam đỉnh cao',
       true, 4, 4, true, '2025-06-19 21:00:00',
       'Beta Cinemas Ung Văn Khiêm', '3D', 60000.00),

      (4, 7, 5, 'Hoạt hình đẹp, âm nhạc hay.', 'HOAT_DONG',
       'Hoạt hình Disney xuất sắc',
       true, 1, 6, true, '2025-06-17 10:00:00',
       'Beta Cinemas TRMall Phú Quốc', '3D', 60000.00),

      (5, 9, 5, 'Diễn xuất xuất sắc của Joaquin Phoenix.', 'HOAT_DONG',
       'Diễn xuất đỉnh cao',
       true, 8, 8, true, '2025-06-16 21:00:00',
       'Beta Cinemas Quang Trung', 'IMAX', 80000.00),

      (7, 1, 5, 'Phim chiến tranh ấn tượng.', 'HOAT_DONG',
       'Kỹ thuật quay phim đỉnh cao',
       true, 7, 7, true, '2025-06-14 20:00:00',
       'Beta Cinemas Thanh Xuân', 'IMAX', 80000.00);

-- Bảng 29: Bảng checkin vé
CREATE TABLE IF NOT EXISTS checkin_ve
(
    id_checkin      SERIAL PRIMARY KEY,
    id_ve_phim      INT            NOT NULL REFERENCES ve_phim (id_ve_phim) ON DELETE CASCADE,
    thoi_gian_checkin TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    trang_thai      VARCHAR(20)    DEFAULT 'DA_CHECKIN' 
        CHECK (trang_thai IN ('DA_CHECKIN', 'DA_HUY')),
    ghi_chu         TEXT,
    id_nhan_vien_checkin INT       REFERENCES nhan_vien (id_nhan_vien),
    CONSTRAINT unique_ve_checkin UNIQUE (id_ve_phim)
);

-- Index cho bảng checkin_ve
CREATE INDEX IF NOT EXISTS idx_checkin_ve_thoi_gian ON checkin_ve (thoi_gian_checkin);
CREATE INDEX IF NOT EXISTS idx_checkin_ve_trang_thai ON checkin_ve (trang_thai);

-- Function kiểm tra thời gian checkin hợp lệ
CREATE OR REPLACE FUNCTION kiem_tra_thoi_gian_checkin()
    RETURNS TRIGGER AS
$$
DECLARE
    thoi_gian_chieu TIMESTAMP;
    thoi_gian_checkin_hop_le TIMESTAMP;
    thoi_gian_checkin_toi_thieu TIMESTAMP;
BEGIN
    -- Lấy thời gian chiếu từ suất chiếu
    SELECT s.ngay_chieu + s.thoi_gian_bat_dau INTO thoi_gian_chieu
    FROM suat_chieu s
    JOIN ve_phim v ON s.id_suat_chieu = v.id_suat_chieu
    WHERE v.id_ve_phim = NEW.id_ve_phim;
    
    -- Thời gian checkin hợp lệ: trước giờ chiếu 1 tiếng
    thoi_gian_checkin_hop_le := thoi_gian_chieu - INTERVAL '1 hour';
    
    -- Thời gian checkin tối thiểu: trước giờ chiếu 30 phút
    thoi_gian_checkin_toi_thieu := thoi_gian_chieu - INTERVAL '30 minutes';
    
    -- Kiểm tra thời gian checkin
    IF NEW.thoi_gian_checkin > thoi_gian_chieu THEN
        RAISE EXCEPTION 'Không thể checkin sau giờ chiếu phim';
    END IF;
    
    IF NEW.thoi_gian_checkin < thoi_gian_checkin_hop_le THEN
        RAISE EXCEPTION 'Chỉ được checkin trước giờ chiếu 1 tiếng';
    END IF;
    
    IF NEW.thoi_gian_checkin < thoi_gian_checkin_toi_thieu THEN
        RAISE WARNING 'Checkin quá sớm, nên checkin trong khoảng 30 phút trước giờ chiếu';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger kiểm tra thời gian checkin
CREATE TRIGGER trg_kiem_tra_thoi_gian_checkin
    BEFORE INSERT OR UPDATE OF thoi_gian_checkin
    ON checkin_ve
    FOR EACH ROW
EXECUTE FUNCTION kiem_tra_thoi_gian_checkin();

-- Function tự động cập nhật trạng thái vé sau khi checkin
CREATE OR REPLACE FUNCTION cap_nhat_trang_thai_ve_sau_checkin()
    RETURNS TRIGGER AS
$$
BEGIN
    -- Cập nhật trạng thái vé thành 'DA_BAN' sau khi checkin
    UPDATE ve_phim
    SET trang_thai = 'DA_BAN',
        ngay_cap_nhat = CURRENT_TIMESTAMP
    WHERE id_ve_phim = NEW.id_ve_phim;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger cập nhật trạng thái vé sau checkin
CREATE TRIGGER trg_cap_nhat_ve_sau_checkin
    AFTER INSERT
    ON checkin_ve
    FOR EACH ROW
EXECUTE FUNCTION cap_nhat_trang_thai_ve_sau_checkin();

-- Function kiểm tra vé đã được thanh toán chưa trước khi checkin
CREATE OR REPLACE FUNCTION kiem_tra_ve_da_thanh_toan()
    RETURNS TRIGGER AS
$$
DECLARE
    trang_thai_ve VARCHAR(20);
BEGIN
    -- Lấy trạng thái vé
    SELECT trang_thai INTO trang_thai_ve
    FROM ve_phim
    WHERE id_ve_phim = NEW.id_ve_phim;
    
    -- Kiểm tra vé đã được thanh toán chưa
    IF trang_thai_ve != 'DA_BAN' THEN
        RAISE EXCEPTION 'Chỉ có thể checkin vé đã thanh toán';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger kiểm tra vé đã thanh toán
CREATE TRIGGER trg_kiem_tra_ve_da_thanh_toan
    BEFORE INSERT
    ON checkin_ve
    FOR EACH ROW
EXECUTE FUNCTION kiem_tra_ve_da_thanh_toan();

-- View: Danh sách vé đã checkin hôm nay
CREATE OR REPLACE VIEW v_ve_da_checkin_hom_nay AS
SELECT 
    cv.id_checkin,
    cv.thoi_gian_checkin,
    v.ma_ve,
    p.ten_phim,
    s.ngay_chieu,
    s.thoi_gian_bat_dau,
    kh.ten_khach_hang,
    nv.ten_nhan_vien as nhan_vien_checkin,
    pc.ten_phong_chieu,
    r.ten_rap_chieu
FROM checkin_ve cv
JOIN ve_phim v ON cv.id_ve_phim = v.id_ve_phim
JOIN suat_chieu s ON v.id_suat_chieu = s.id_suat_chieu
JOIN phim p ON v.id_phim = p.id_phim
JOIN khach_hang kh ON v.id_khach_hang = kh.id_khach_hang
JOIN phong_chieu pc ON v.id_phong_chieu = pc.id_phong_chieu
JOIN rap_chieu r ON pc.id_rap_chieu = r.id_rap_chieu
LEFT JOIN nhan_vien nv ON cv.id_nhan_vien_checkin = nv.id_nhan_vien
WHERE DATE(cv.thoi_gian_checkin) = CURRENT_DATE
ORDER BY cv.thoi_gian_checkin DESC;

-- View: Thống kê checkin theo ngày
CREATE OR REPLACE VIEW v_thong_ke_checkin_theo_ngay AS
SELECT 
    DATE(cv.thoi_gian_checkin) as ngay_checkin,
    COUNT(*) as so_ve_da_checkin,
    COUNT(DISTINCT v.id_khach_hang) as so_khach_hang,
    COUNT(DISTINCT v.id_phim) as so_phim,
    COUNT(DISTINCT r.id_rap_chieu) as so_rap
FROM checkin_ve cv
JOIN ve_phim v ON cv.id_ve_phim = v.id_ve_phim
JOIN phong_chieu pc ON v.id_phong_chieu = pc.id_phong_chieu
JOIN rap_chieu r ON pc.id_rap_chieu = r.id_rap_chieu
GROUP BY DATE(cv.thoi_gian_checkin)
ORDER BY ngay_checkin DESC;

-- CẬP NHẬT DỮ LIỆU MẪU
-- =====================================================

-- Insert dữ liệu cho bảng CheckinVe
INSERT INTO checkin_ve (id_ve_phim, thoi_gian_checkin, trang_thai, id_nhan_vien_checkin, ghi_chu)
VALUES 
    -- Checkin vé cho suất chiếu ngày 25/6 (phim bắt đầu lúc 14:00)
    (1, '2025-06-25 13:15:00', 'DA_CHECKIN', 1, 'Checkin đúng giờ'),
    (2, '2025-06-25 13:30:00', 'DA_CHECKIN', 2, 'Checkin sớm'),
    
    -- Checkin vé cho suất chiếu ngày 25/6 (phim bắt đầu lúc 19:00) 
    (3, '2025-06-25 18:15:00', 'DA_CHECKIN', 3, 'Checkin đúng giờ'),
    
    -- Checkin vé cho suất chiếu ngày 26/6 (phim bắt đầu lúc 10:00)
    (4, '2025-06-26 09:20:00', 'DA_CHECKIN', 4, 'Checkin sớm'),
    (5, '2025-06-26 09:45:00', 'DA_CHECKIN', 5, 'Checkin đúng giờ'),
    
    -- Checkin vé cho suất chiếu ngày 26/6 (phim bắt đầu lúc 15:00)
    (6, '2025-06-26 14:10:00', 'DA_CHECKIN', 6, 'Checkin sớm'),
    (7, '2025-06-26 14:30:00', 'DA_CHECKIN', 7, 'Checkin đúng giờ'),
    
    -- Checkin vé cho suất chiếu ngày 27/6 (phim bắt đầu lúc 20:00)
    (8, '2025-06-27 19:15:00', 'DA_CHECKIN', 8, 'Checkin đúng giờ'),
    (9, '2025-06-27 19:30:00', 'DA_CHECKIN', 9, 'Checkin sớm'),
    
    -- Checkin vé cho suất chiếu ngày 27/6 (phim bắt đầu lúc 13:00)
    (10, '2025-06-27 12:20:00', 'DA_CHECKIN', 10, 'Checkin sớm'),
    (11, '2025-06-27 12:45:00', 'DA_CHECKIN', 1, 'Checkin đúng giờ');



-- Bảng 30: Bảng OTP codes
CREATE TABLE IF NOT EXISTS otp_codes (
    id SERIAL PRIMARY KEY,
    phone VARCHAR(15) NOT NULL,
    otp_code VARCHAR(10) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    is_used BOOLEAN DEFAULT FALSE
);

-- Index cho bảng otp_codes
CREATE INDEX IF NOT EXISTS idx_otp_codes_phone ON otp_codes (phone);
CREATE INDEX IF NOT EXISTS idx_otp_codes_expires_at ON otp_codes (expires_at);

-- Bảng 31: Bảng review images
CREATE TABLE IF NOT EXISTS review_images (
    id SERIAL PRIMARY KEY,
    id_danh_gia INT NOT NULL REFERENCES danh_gia_phim (id_danh_gia) ON DELETE CASCADE,
    url_hinh_anh VARCHAR(500) NOT NULL,
    mo_ta TEXT,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index cho bảng review_images
CREATE INDEX IF NOT EXISTS idx_review_images_danh_gia ON review_images (id_danh_gia);

-- Bảng 32: Bảng review replies
CREATE TABLE IF NOT EXISTS review_replies (
    id SERIAL PRIMARY KEY,
    id_danh_gia INT NOT NULL REFERENCES danh_gia_phim (id_danh_gia) ON DELETE CASCADE,
    id_nhan_vien INT REFERENCES nhan_vien (id_nhan_vien),
    noi_dung_phan_hoi TEXT NOT NULL,
    ngay_phan_hoi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    trang_thai VARCHAR(20) DEFAULT 'HOAT_DONG' CHECK (trang_thai IN ('HOAT_DONG', 'KHONG_HOAT_DONG'))
);

-- Index cho bảng review_replies
CREATE INDEX IF NOT EXISTS idx_review_replies_danh_gia ON review_replies (id_danh_gia);
CREATE INDEX IF NOT EXISTS idx_review_replies_nhan_vien ON review_replies (id_nhan_vien);

-- Indexes cho hệ thống khuyến mãi
CREATE INDEX IF NOT EXISTS idx_chien_dich_ngay ON chien_dich_khuyen_mai(ngay_bat_dau, ngay_ket_thuc);
CREATE INDEX IF NOT EXISTS idx_chien_dich_trang_thai ON chien_dich_khuyen_mai(trang_thai);
CREATE INDEX IF NOT EXISTS idx_khuyen_mai_chien_dich ON khuyen_mai(id_chien_dich);
CREATE INDEX IF NOT EXISTS idx_khuyen_mai_trang_thai ON khuyen_mai(trang_thai);
CREATE INDEX IF NOT EXISTS idx_lich_su_khuyen_mai_ngay ON lich_su_khuyen_mai(ngay_su_dung);
CREATE INDEX IF NOT EXISTS idx_lich_su_khuyen_mai_khach_hang ON lich_su_khuyen_mai(id_khach_hang);
CREATE INDEX IF NOT EXISTS idx_lich_su_khuyen_mai_ve_phim ON lich_su_khuyen_mai(id_ve_phim);

-- Indexes cho hệ thống review nâng cao
CREATE INDEX IF NOT EXISTS idx_review_media_danh_gia ON review_media(id_danh_gia);
CREATE INDEX IF NOT EXISTS idx_review_media_loai ON review_media(loai_media);
CREATE INDEX IF NOT EXISTS idx_review_tags_danh_gia ON review_tags(id_danh_gia);
CREATE INDEX IF NOT EXISTS idx_review_tags_ten ON review_tags(ten_tag);
CREATE INDEX IF NOT EXISTS idx_user_badges_khach_hang ON user_badges(id_khach_hang);
CREATE INDEX IF NOT EXISTS idx_ai_summaries_phim ON ai_summaries(id_phim);
CREATE INDEX IF NOT EXISTS idx_ai_summaries_trang_thai ON ai_summaries(trang_thai);

-- Indexes cho hệ thống điểm thưởng
CREATE INDEX IF NOT EXISTS idx_quy_tac_diem_thuong_loai ON quy_tac_diem_thuong(loai_hanh_dong);
CREATE INDEX IF NOT EXISTS idx_quy_tac_diem_thuong_trang_thai ON quy_tac_diem_thuong(trang_thai);
CREATE INDEX IF NOT EXISTS idx_lich_su_diem_thuong_khach_hang ON lich_su_diem_thuong(id_khach_hang);
CREATE INDEX IF NOT EXISTS idx_lich_su_diem_thuong_loai ON lich_su_diem_thuong(loai_hanh_dong);
CREATE INDEX IF NOT EXISTS idx_lich_su_diem_thuong_ngay ON lich_su_diem_thuong(ngay_nhan);

-- Indexes cho hệ thống chat
CREATE INDEX IF NOT EXISTS idx_phong_chat_id_khach_hang ON phong_chat (id_khach_hang);
CREATE INDEX IF NOT EXISTS idx_phong_chat_id_nhan_vien ON phong_chat (id_nhan_vien);
CREATE INDEX IF NOT EXISTS idx_phong_chat_trang_thai ON phong_chat (trang_thai);
CREATE INDEX IF NOT EXISTS idx_phong_chat_muc_do_uu_tien ON phong_chat (muc_do_uu_tien);
CREATE INDEX IF NOT EXISTS idx_phong_chat_thoi_gian_tin_nhan_cuoi ON phong_chat (thoi_gian_tin_nhan_cuoi);
CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_ma_phong_chat ON tin_nhan_chat (ma_phong_chat);
CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_id_nguoi_gui ON tin_nhan_chat (id_nguoi_gui);
CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_loai_nguoi_gui ON tin_nhan_chat (loai_nguoi_gui);
CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_thoi_gian_tao ON tin_nhan_chat (thoi_gian_tao);
CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_da_doc ON tin_nhan_chat (da_doc);
CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_da_xoa ON tin_nhan_chat (da_xoa);

-- Bảng 33: Bảng chiến dịch khuyến mãi
CREATE TABLE IF NOT EXISTS chien_dich_khuyen_mai (
    id_chien_dich SERIAL PRIMARY KEY,
    ten_chien_dich VARCHAR(100) NOT NULL,
    mo_ta TEXT,
    ngay_bat_dau DATE NOT NULL,
    ngay_ket_thuc DATE NOT NULL,
    trang_thai VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG','HET_HAN','CHUA_AP_DUNG')),
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 34: Bảng khuyến mãi
CREATE TABLE IF NOT EXISTS khuyen_mai (
    id_khuyen_mai SERIAL PRIMARY KEY,
    id_chien_dich INT NOT NULL REFERENCES chien_dich_khuyen_mai(id_chien_dich) ON DELETE CASCADE,
    loai_khuyen_mai VARCHAR(20) NOT NULL
        CHECK (loai_khuyen_mai IN ('PHAN_TRAM','TIEN_MAT')),
    gia_tri NUMERIC(10,2) NOT NULL CHECK (gia_tri > 0),
    mo_ta TEXT,
    trang_thai VARCHAR(20) DEFAULT 'HOAT_DONG'
        CHECK (trang_thai IN ('HOAT_DONG','HET_HAN','CHUA_AP_DUNG')),
    so_luong_toi_da INTEGER DEFAULT 0 CHECK (so_luong_toi_da >= 0),
    so_luong_da_su_dung INTEGER DEFAULT 0 CHECK (so_luong_da_su_dung >= 0),
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 35: Bảng khuyến mãi theo đối tượng
CREATE TABLE IF NOT EXISTS khuyen_mai_doi_tuong (
    id_doi_tuong SERIAL PRIMARY KEY,
    id_khuyen_mai INT NOT NULL REFERENCES khuyen_mai(id_khuyen_mai) ON DELETE CASCADE,
    doi_tuong VARCHAR(20) NOT NULL
        CHECK (doi_tuong IN ('SINH_VIEN','TRE_EM','NGUOI_CAO_TUOI','VIP')),
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 36: Bảng lịch sử sử dụng khuyến mãi
CREATE TABLE IF NOT EXISTS lich_su_khuyen_mai (
    id_lich_su SERIAL PRIMARY KEY,
    id_khuyen_mai INT NOT NULL REFERENCES khuyen_mai(id_khuyen_mai),
    id_ve_phim INT NOT NULL REFERENCES ve_phim(id_ve_phim),
    id_khach_hang INT NOT NULL REFERENCES khach_hang(id_khach_hang),
    so_tien_giam DECIMAL(10,2) NOT NULL CHECK (so_tien_giam >= 0),
    ngay_su_dung TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 37: Bảng review media
CREATE TABLE IF NOT EXISTS review_media (
    id BIGSERIAL PRIMARY KEY,
    id_danh_gia INTEGER NOT NULL REFERENCES danh_gia_phim(id_danh_gia) ON DELETE CASCADE,
    url_media VARCHAR(500) NOT NULL,
    loai_media VARCHAR(20) NOT NULL CHECK (loai_media IN ('IMAGE', 'VIDEO')),
    mo_ta TEXT,
    thoi_luong_video INTEGER, -- Thời lượng video (giây)
    kich_thuoc_file BIGINT,   -- Kích thước file (bytes)
    duoi_file VARCHAR(10),    -- .jpg, .mp4, etc.
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 38: Bảng review tags
CREATE TABLE IF NOT EXISTS review_tags (
    id BIGSERIAL PRIMARY KEY,
    id_danh_gia INTEGER NOT NULL REFERENCES danh_gia_phim(id_danh_gia) ON DELETE CASCADE,
    ten_tag VARCHAR(50) NOT NULL,
    mau_sac VARCHAR(20),
    so_luot_su_dung INTEGER DEFAULT 0,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 39: Bảng user badges
CREATE TABLE IF NOT EXISTS user_badges (
    id BIGSERIAL PRIMARY KEY,
    id_khach_hang INTEGER NOT NULL REFERENCES khach_hang(id_khach_hang) ON DELETE CASCADE,
    ten_badge VARCHAR(100) NOT NULL,
    mo_ta TEXT,
    icon_url VARCHAR(500),
    loai_badge VARCHAR(50),
    diem_cong INTEGER DEFAULT 0,
    ngay_nhan TIMESTAMP,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 40: Bảng AI summaries
CREATE TABLE IF NOT EXISTS ai_summaries (
    id BIGSERIAL PRIMARY KEY,
    id_phim INTEGER NOT NULL REFERENCES phim(id_phim) ON DELETE CASCADE,
    noi_dung_tong_hop TEXT,
    danh_gia_tong_the NUMERIC(4,1) DEFAULT 0,
    danh_gia_thong_diep NUMERIC(4,1) DEFAULT 0,
    danh_gia_kich_ban NUMERIC(4,1) DEFAULT 0,
    danh_gia_cam_xuc NUMERIC(4,1) DEFAULT 0,
    so_luot_thich INTEGER DEFAULT 0,
    so_luot_khong_thich INTEGER DEFAULT 0,
    trang_thai VARCHAR(20) DEFAULT 'HOAT_DONG',
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP
);

-- Bảng 41: Bảng quy tắc điểm thưởng
CREATE TABLE IF NOT EXISTS quy_tac_diem_thuong (
    id BIGSERIAL PRIMARY KEY,
    ten_quy_tac VARCHAR(100) NOT NULL,
    mo_ta TEXT,
    loai_hanh_dong VARCHAR(50) NOT NULL, -- REVIEW, XEM_PHIM, TAN_GIA, etc.
    dieu_kien TEXT, -- Điều kiện để nhận điểm
    so_diem INTEGER NOT NULL DEFAULT 0,
    trang_thai VARCHAR(20) DEFAULT 'HOAT_DONG',
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP
);

-- Bảng 42: Bảng lịch sử điểm thưởng
CREATE TABLE IF NOT EXISTS lich_su_diem_thuong (
    id BIGSERIAL PRIMARY KEY,
    id_khach_hang INTEGER NOT NULL REFERENCES khach_hang(id_khach_hang) ON DELETE CASCADE,
    id_quy_tac INTEGER REFERENCES quy_tac_diem_thuong(id) ON DELETE SET NULL,
    loai_hanh_dong VARCHAR(50) NOT NULL,
    so_diem INTEGER NOT NULL,
    mo_ta TEXT,
    id_tham_chieu INTEGER, -- ID của hành động gây ra điểm (review, vé, etc.)
    ngay_nhan TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 43: Bảng phòng chat
CREATE TABLE IF NOT EXISTS phong_chat (
    id_phong_chat SERIAL PRIMARY KEY,
    ma_phong_chat VARCHAR(50) UNIQUE NOT NULL,
    ten_phong_chat VARCHAR(200),
    loai_phong_chat VARCHAR(50) NOT NULL DEFAULT 'HO_TRO_KHACH_HANG',
    id_khach_hang INT REFERENCES khach_hang (id_khach_hang) ON DELETE CASCADE,
    id_nhan_vien INT REFERENCES nhan_vien (id_nhan_vien) ON DELETE SET NULL,
    dang_hoat_dong BOOLEAN NOT NULL DEFAULT true,
    thoi_gian_tin_nhan_cuoi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    thoi_gian_tao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    thoi_gian_dong TIMESTAMP,
    trang_thai VARCHAR(20) DEFAULT 'MO' CHECK (trang_thai IN ('MO', 'DONG', 'CHO_XU_LY')),
    muc_do_uu_tien VARCHAR(20) DEFAULT 'BINH_THUONG' CHECK (muc_do_uu_tien IN ('THAP', 'BINH_THUONG', 'CAO', 'KHAN_CAP')),
    nhan_dan TEXT
);

-- Bảng 44: Bảng tin nhắn chat
CREATE TABLE IF NOT EXISTS tin_nhan_chat (
    id_tin_nhan SERIAL PRIMARY KEY,
    ma_phong_chat VARCHAR(50) NOT NULL REFERENCES phong_chat (ma_phong_chat) ON DELETE CASCADE,
    id_nguoi_gui INT REFERENCES tai_khoan_nguoi_dung (id_user_account) ON DELETE SET NULL,
    ten_nguoi_gui VARCHAR(100) NOT NULL,
    loai_nguoi_gui VARCHAR(20) NOT NULL CHECK (loai_nguoi_gui IN ('KHACH_HANG', 'NHAN_VIEN', 'QUAN_TRI', 'HE_THONG')),
    noi_dung_tin_nhan TEXT NOT NULL,
    loai_tin_nhan VARCHAR(20) NOT NULL DEFAULT 'VAN_BAN' CHECK (loai_tin_nhan IN ('VAN_BAN', 'HINH_ANH', 'TAP_TIN', 'HE_THONG')),
    url_tap_tin VARCHAR(500),
    ten_tap_tin VARCHAR(200),
    kich_thuoc_tap_tin BIGINT,
    da_doc BOOLEAN NOT NULL DEFAULT false,
    da_xoa BOOLEAN NOT NULL DEFAULT false,
    thoi_gian_tao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    thoi_gian_doc TIMESTAMP,
    id_tin_nhan_phan_hoi INT REFERENCES tin_nhan_chat (id_tin_nhan) ON DELETE SET NULL,
    trang_thai_tin_nhan VARCHAR(20) DEFAULT 'DA_GUI' CHECK (trang_thai_tin_nhan IN ('DA_GUI', 'DA_NHAN', 'DA_DOC', 'THAT_BAI'))
);

-- Bảng 45: Bảng phòng chat nhân viên
CREATE TABLE IF NOT EXISTS phong_chat_nhan_vien (
    id_phong_chat_nhan_vien SERIAL PRIMARY KEY,
    id_phong_chat INT NOT NULL REFERENCES phong_chat (id_phong_chat) ON DELETE CASCADE,
    id_nhan_vien INT NOT NULL REFERENCES nhan_vien (id_nhan_vien) ON DELETE CASCADE,
    vai_tro VARCHAR(20) CHECK (vai_tro IN ('NHAN_VIEN_CHINH', 'NHAN_VIEN_PHU')) DEFAULT 'NHAN_VIEN_PHU',
    ngay_tham_gia TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Cập nhật bảng hoa_don để thêm mã giao dịch và mã đặt vé
ALTER TABLE hoa_don 
ADD COLUMN IF NOT EXISTS ma_giao_dich VARCHAR(50) UNIQUE,
ADD COLUMN IF NOT EXISTS ma_dat_ve VARCHAR(50) UNIQUE,
ADD CONSTRAINT hoa_don_owner_check CHECK (
    (loai_hoa_don = 'Online' AND id_khach_hang IS NOT NULL) OR
    (loai_hoa_don = 'Tai_Quay' AND id_nhan_vien IS NOT NULL)
),
ADD COLUMN IF NOT EXISTS trang_thai_email VARCHAR(20) DEFAULT 'CHUA_GUI',
ADD COLUMN IF NOT EXISTS ngay_gui_email TIMESTAMP;

-- Cập nhật bảng danh_gia_phim để thêm cột mới
ALTER TABLE danh_gia_phim
ADD COLUMN IF NOT EXISTS phuong_thuc_mua VARCHAR(50),
ADD COLUMN IF NOT EXISTS diem_cong INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS co_video BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS so_luot_xem INTEGER DEFAULT 0;

-- Cập nhật bảng khach_hang để thêm cột mới (chỉ thêm so_danh_gia vì diem_tich_luy đã có)
ALTER TABLE khach_hang
ADD COLUMN IF NOT EXISTS so_danh_gia INTEGER DEFAULT 0;

-- Tạo index cho mã giao dịch và mã đặt vé
CREATE INDEX IF NOT EXISTS idx_hoa_don_ma_giao_dich ON hoa_don (ma_giao_dich);
CREATE INDEX IF NOT EXISTS idx_hoa_don_ma_dat_ve ON hoa_don (ma_dat_ve);

-- Bảng 46: Bảng email templates
CREATE TABLE IF NOT EXISTS email_templates (
    id_template SERIAL PRIMARY KEY,
    ten_template VARCHAR(100) NOT NULL UNIQUE,
    tieu_de VARCHAR(200) NOT NULL,
    noi_dung_html TEXT NOT NULL,
    noi_dung_text TEXT,
    loai_template VARCHAR(50) NOT NULL, -- BOOKING_CONFIRMATION, PAYMENT_SUCCESS, etc.
    trang_thai BOOLEAN DEFAULT true,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_cap_nhat TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 47: Bảng email history
CREATE TABLE IF NOT EXISTS email_history (
    id_email SERIAL PRIMARY KEY,
    hoa_don_id INT REFERENCES hoa_don (id_hoa_don) ON DELETE CASCADE,
    template_id INT REFERENCES email_templates (id_template),
    email_nguoi_nhan VARCHAR(255) NOT NULL,
    tieu_de VARCHAR(200) NOT NULL,
    noi_dung_html TEXT,
    noi_dung_text TEXT,
    trang_thai VARCHAR(20) DEFAULT 'PENDING', -- PENDING, SENT, FAILED
    loi_gui VARCHAR(500),
    ngay_gui TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ngay_thanh_cong TIMESTAMP,
    so_lan_thu_lai INTEGER DEFAULT 0
);

-- Index cho email history
CREATE INDEX IF NOT EXISTS idx_email_history_hoa_don ON email_history (hoa_don_id);
CREATE INDEX IF NOT EXISTS idx_email_history_trang_thai ON email_history (trang_thai);
CREATE INDEX IF NOT EXISTS idx_email_history_ngay_gui ON email_history (ngay_gui);

-- Trigger để cập nhật ngay_cap_nhat
CREATE OR REPLACE FUNCTION update_email_templates_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.ngay_cap_nhat = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_email_templates_updated_at
    BEFORE UPDATE ON email_templates
    FOR EACH ROW
EXECUTE FUNCTION update_email_templates_updated_at();


DO $$
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.table_constraints
            WHERE constraint_name = 'fk_khach_hang_avatar'
              AND table_name = 'khach_hang'
              AND constraint_type = 'FOREIGN KEY'
        ) THEN
            ALTER TABLE khach_hang
                ADD CONSTRAINT fk_khach_hang_avatar
                    FOREIGN KEY (id_avatar) REFERENCES avatars(id) ON DELETE SET NULL;
        END IF;
    END $$;

--ép unique với giá trị khác NULL
CREATE UNIQUE INDEX IF NOT EXISTS uq_tknd_email_not_null
    ON tai_khoan_nguoi_dung (email) WHERE email IS NOT NULL;


UPDATE hinh_anh
SET url = CASE
              WHEN loai_hinh_anh = 'POSTER' THEN '/uploads/posters/' || ten_hinh_anh
              WHEN loai_hinh_anh = 'BANNER' THEN '/uploads/banners/' || ten_hinh_anh
              ELSE '/uploads/' || lower(loai_hinh_anh) || '/' || ten_hinh_anh
    END
WHERE url LIKE '/images/%' OR url LIKE '%/';

-- =====================================================
-- PERFORMANCE OPTIMIZATION INDEXES
-- =====================================================
-- Additional indexes for better query performance

-- 1. Booking System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_hoa_don_khach_hang_ngay 
ON hoa_don(id_khach_hang, ngay_dat);

CREATE INDEX IF NOT EXISTS idx_hoa_don_so_dien_thoai 
ON hoa_don(so_dien_thoai);

-- 2. Showtime System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_suat_chieu_phim_ngay 
ON suat_chieu(id_phim, ngay_chieu);

CREATE INDEX IF NOT EXISTS idx_suat_chieu_phong_ngay 
ON suat_chieu(id_phong_chieu, ngay_chieu);

CREATE INDEX IF NOT EXISTS idx_suat_chieu_trang_thai 
ON suat_chieu(trang_thai);

-- 3. Movie System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_phim_ngay_phat_hanh 
ON phim(ngay_phat_hanh);

-- GIN index for full-text search on movie names (Vietnamese)
CREATE INDEX IF NOT EXISTS idx_phim_ten_phim 
ON phim USING gin(to_tsvector('vietnamese', ten_phim));

-- 4. Seat System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_phong_chieu 
ON ghe_ngoi(id_phong_chieu);

CREATE INDEX IF NOT EXISTS idx_ghe_ngoi_trang_thai 
ON ghe_ngoi(trang_thai);

-- 5. User System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_tai_khoan_ten_dang_nhap 
ON tai_khoan_nguoi_dung(ten_dang_nhap);

CREATE INDEX IF NOT EXISTS idx_khach_hang_so_dien_thoai 
ON khach_hang(so_dien_thoai);

-- 6. Review System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_danh_gia_phim_phim 
ON danh_gia_phim(id_phim);

CREATE INDEX IF NOT EXISTS idx_danh_gia_phim_khach_hang 
ON danh_gia_phim(id_khach_hang);

-- 7. Promotion System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_khuyen_mai_trang_thai 
ON khuyen_mai(trang_thai);

CREATE INDEX IF NOT EXISTS idx_chien_dich_khuyen_mai_trang_thai 
ON chien_dich_khuyen_mai(trang_thai);

-- 8. Chat System Performance Indexes
CREATE INDEX IF NOT EXISTS idx_phong_chat_khach_hang_trang_thai 
ON phong_chat(id_khach_hang, trang_thai);

CREATE INDEX IF NOT EXISTS idx_tin_nhan_chat_phong_thoi_gian 
ON tin_nhan_chat(ma_phong_chat, thoi_gian_tao);

-- =====================================================
-- ANALYZE TABLES FOR BETTER QUERY PLANNING
-- =====================================================
-- Update table statistics for better query planning

ANALYZE hoa_don;
ANALYZE suat_chieu;
ANALYZE phim;
ANALYZE ghe_ngoi;
ANALYZE tai_khoan_nguoi_dung;
ANALYZE khach_hang;
ANALYZE rap_chieu;
ANALYZE phong_chieu;
ANALYZE the_loai;
ANALYZE dao_dien;
ANALYZE dien_vien;
ANALYZE danh_gia_phim;
ANALYZE khuyen_mai;
ANALYZE chien_dich_khuyen_mai;
ANALYZE phong_chat;
ANALYZE tin_nhan_chat;

-- =====================================================
-- FIX USER ACCOUNT QUERIES - Minimal SQL Script
-- =====================================================
-- Script này chỉ sửa những vấn đề cần thiết cho UserAccountRepository

-- 1. Đảm bảo tất cả user account có avatar_url
UPDATE tai_khoan_nguoi_dung 
SET avatar_url = '/images/avatars/default.png' 
WHERE avatar_url IS NULL OR avatar_url = '';

-- 2. Cập nhật thông tin user account (không có ngay_tao và ngay_cap_nhat trong schema)

-- 4. Tạo indexes để tối ưu performance cho queries
-- CREATE INDEX IF NOT EXISTS idx_tai_khoan_ngay_tao ON tai_khoan_nguoi_dung(ngay_tao); -- Cột không tồn tại
CREATE INDEX IF NOT EXISTS idx_tai_khoan_vai_tro ON tai_khoan_nguoi_dung(id_vai_tro);
CREATE INDEX IF NOT EXISTS idx_tai_khoan_trang_thai ON tai_khoan_nguoi_dung(trang_thai);
CREATE INDEX IF NOT EXISTS idx_hoa_don_khach_hang ON hoa_don(id_khach_hang);
CREATE INDEX IF NOT EXISTS idx_hoa_don_ngay_tao ON hoa_don(ngay_tao);

-- 5. Tạo view để dễ dàng query thống kê
CREATE OR REPLACE VIEW user_statistics_view AS
SELECT 
    ua.id_user_account,
    ua.ten_dang_nhap,
    ua.email,
    r.ten_vai_tro,
    ua.trang_thai,
    ua.avatar_url,
    COUNT(hd.id_hoa_don) as so_hoa_don,
    COALESCE(SUM(hd.tong_tien), 0) as tong_tien_da_mua
FROM tai_khoan_nguoi_dung ua
LEFT JOIN vai_tro r ON ua.id_vai_tro = r.id_role
LEFT JOIN khach_hang kh ON ua.id_khach_hang = kh.id_khach_hang
LEFT JOIN hoa_don hd ON kh.id_khach_hang = hd.id_khach_hang
GROUP BY ua.id_user_account, ua.ten_dang_nhap, ua.email, r.ten_vai_tro, ua.trang_thai, ua.avatar_url;

-- =====================================================
-- UPDATE NHAN VIEN TABLE
-- =====================================================
-- Chuyển nhân viên có chức vụ 'KyThuat', 'VeSinh' thành 'BanVe'
UPDATE nhan_vien 
SET chuc_vu = 'BAN_BAP_NUOC' 
WHERE chuc_vu IN ('KyThuat', 'VeSinh');

-- Chuyển nhân viên có loại hợp đồng 'ThuViec', 'ThoiVu' thành 'CHINH_THUC'
UPDATE nhan_vien 
SET loai_hop_dong = 'CHINH_THUC' 
WHERE loai_hop_dong IN ('ThuViec', 'ThoiVu');

-- =====================================================
-- INSERT PHONG CHIEU SAFE
-- =====================================================
-- Insert phòng chiếu an toàn dựa trên dữ liệu hiện có

-- 1. Xóa dữ liệu phòng chiếu cũ (nếu có)
DELETE FROM phong_chieu;

-- 2. Insert phòng chiếu cho từng rạp chiếu hiện có
-- Sử dụng subquery để lấy ID thực tế từ bảng rap_chieu

-- Rạp 1
INSERT INTO phong_chieu (ten_phong_chieu, dien_tich_phong, trang_thai, id_rap_chieu)
SELECT 
    'Phòng ' || generate_series(1, 10),
    120.0 + (generate_series(1, 10) * 5.0),
    'HOAT_DONG',
    (SELECT id_rap_chieu FROM rap_chieu ORDER BY id_rap_chieu LIMIT 1 OFFSET 0);

-- Rạp 2
INSERT INTO phong_chieu (ten_phong_chieu, dien_tich_phong, trang_thai, id_rap_chieu)
SELECT 
    'Phòng ' || generate_series(1, 10),
    120.0 + (generate_series(1, 10) * 5.0),
    'HOAT_DONG',
    (SELECT id_rap_chieu FROM rap_chieu ORDER BY id_rap_chieu LIMIT 1 OFFSET 1);

-- Rạp 3
INSERT INTO phong_chieu (ten_phong_chieu, dien_tich_phong, trang_thai, id_rap_chieu)
SELECT 
    'Phòng ' || generate_series(1, 10),
    120.0 + (generate_series(1, 10) * 5.0),
    'HOAT_DONG',
    (SELECT id_rap_chieu FROM rap_chieu ORDER BY id_rap_chieu LIMIT 1 OFFSET 2);

-- Rạp 4
INSERT INTO phong_chieu (ten_phong_chieu, dien_tich_phong, trang_thai, id_rap_chieu)
SELECT 
    'Phòng ' || generate_series(1, 10),
    120.0 + (generate_series(1, 10) * 5.0),
    'HOAT_DONG',
    (SELECT id_rap_chieu FROM rap_chieu ORDER BY id_rap_chieu LIMIT 1 OFFSET 3);

-- Rạp 5
INSERT INTO phong_chieu (ten_phong_chieu, dien_tich_phong, trang_thai, id_rap_chieu)
SELECT 
    'Phòng ' || generate_series(1, 10),
    120.0 + (generate_series(1, 10) * 5.0),
    'HOAT_DONG',
    (SELECT id_rap_chieu FROM rap_chieu ORDER BY id_rap_chieu LIMIT 1 OFFSET 4);

select * from vai_tro;
select * from rap_chieu;
select * from phong_chieu;
select * from phim;
select * from the_loai;
select * from phim_the_loai;
select * from dao_dien;
select * from phim_dao_dien;
select * from dien_vien;
select * from phim_dien_vien;
select * from hinh_anh;
select * from trailer;
select * from khach_hang;
select * from avatars;
select * from nhan_vien;
select * from tai_khoan_nguoi_dung;
select * from tai_khoan_xa_hoi;
select * from voucher;
select * from khach_hang_voucher;
select * from hoa_don;
select * from thanh_toan;
select * from ghe_ngoi;
select * from gia_ve_suat_chieu;
select * from suat_chieu;
select * from ve_phim;
select * from combo_an_uong;
select * from danh_gia_phim;
select * from hoa_don_combo;
select * from checkin_ve;
select * from otp_codes;
select * from review_images;
select * from review_replies;
select * from chien_dich_khuyen_mai;
select * from khuyen_mai;
select * from khuyen_mai_doi_tuong;
select * from lich_su_khuyen_mai;
select * from review_media;
select * from review_tags;
select * from user_badges;
select * from ai_summaries;
select * from quy_tac_diem_thuong;
select * from lich_su_diem_thuong;
select * from phong_chat;
select * from tin_nhan_chat;
select * from phong_chat_nhan_vien;
select * from email_templates;
select * from email_history;
