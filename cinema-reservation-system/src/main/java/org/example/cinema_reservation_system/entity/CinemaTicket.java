package org.example.cinema_reservation_system.entity;


import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.example.cinema_reservation_system.utils.enums.TrangThaiVePhim;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Entity
@Table(name = "ve_phim")
public class CinemaTicket {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idVePhim;

    @Column(name = "gia_ve", nullable = false)
    private BigDecimal giaVe;

    @Column(name = "ngay_dat", nullable = false)
    private LocalDate ngayDat;

    @ManyToOne
    @JoinColumn(name = "id_suat_chieu", nullable = false)
    private ShowTime suatChieu;

    @ManyToOne
    @JoinColumn(name = "id_khach_hang", nullable = false)
    private Customer khachHang;

    @ManyToOne
    @JoinColumn(name = "id_ghe_ngoi", nullable = false)
    private Seat gheNgoi;

    @ManyToOne
    @JoinColumn(name = "id_hoa_don", nullable = false)
    private Invoice hoaDon;

    @ManyToOne
    @JoinColumn(name = "id_phim", nullable = false)
    private Movie phim;

    @ManyToOne
    @JoinColumn(name = "id_nhan_vien", nullable = false)
    private Staff nhanVien;

    @ManyToOne
    @JoinColumn(name = "id_phong_chieu", nullable = false)
    private Room phongChieu;

    @Enumerated(EnumType.STRING)
    @Column(name = "trang_thai", nullable = false)
    private TrangThaiVePhim trangThai = TrangThaiVePhim.Con_Trong;

    @Column(name = "ma_ve", unique = true, length = 50)
    private String maVe;

    @Column(name = "ngay_tao")
    private LocalDateTime ngayTao;

    @Column(name = "ngay_cap_nhat")
    private LocalDateTime ngayCapNhat;

    @Column(name = "ghi_chu", columnDefinition = "TEXT")
    private String ghiChu;

    @Column(name = "trang_thai_thanh_toan", length = 20)
    private String trangThaiThanhToan = "CHO_THANH_TOAN"; // "CHO_THANH_TOAN", "DA_THANH_TOAN"

    @Column(name = "expireat")
    private Timestamp expireAt;
}