// Fix booking restriction cho phim SẮP_CHIẾU
// Thêm validation trong CinemaTicketServiceImpl.createVePhim()

// File: src/main/java/org/example/cinema_reservation_system/service/cinematicket/CinemaTicketServiceImpl.java

// Thêm import
import org.example.cinema_reservation_system.utils.enums.TrangThaiPhim;

// Sửa method createVePhim() - thêm validation sau dòng 88:

@Override
public CinemaTicketResponseDto createVePhim(CinemaTicketRequestDto dto) {
    // 1. Validate & truy vấn các entity liên quan
    Seat gheNgoi = gheNgoiRepository.findById(dto.getIdGheNgoi())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy ghế ngồi"));
    Movie phim = phimRepository.findById(dto.getIdPhim())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy phim"));
    ShowTime suatChieu = suatChieuRepository.findById(dto.getIdSuatChieu())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy suất chiếu"));
    Customer khachHang = khachHangRepository.findById(dto.getIdKhachHang())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khách hàng"));
    Staff nhanVien = nhanVienRepository.findById(dto.getIdNhanVien())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy nhân viên"));
    Room phongChieu = phongChieuRepository.findById(dto.getIdPhongChieu())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy phòng chiếu"));
    Invoice hoaDon = hoaDonRepository.findById(dto.getIdHoaDon())
            .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy hóa đơn"));
    
    // ========== THÊM VALIDATION CHO PHIM SẮP_CHIẾU ==========
    
    // Kiểm tra phim có phải SẮP_CHIẾU không
    if (phim.getTrangThai() == TrangThaiPhim.SAP_CHIEU) {
        // Kiểm tra ngày phát hành
        LocalDate ngayPhatHanh = phim.getNgayPhatHanh();
        LocalDate ngayHienTai = LocalDate.now();
        
        if (ngayPhatHanh.isAfter(ngayHienTai)) {
            throw new BadRequestException(
                "Không thể đặt vé cho phim chưa phát hành. " +
                "Phim '" + phim.getTenPhim() + "' sẽ phát hành vào ngày " + ngayPhatHanh + ". " +
                "Vui lòng quay lại sau ngày phát hành để đặt vé."
            );
        }
    }
    
    // Kiểm tra suất chiếu có phải của phim SẮP_CHIẾU không
    if (suatChieu.getPhim().getTrangThai() == TrangThaiPhim.SAP_CHIEU) {
        LocalDate ngayPhatHanh = suatChieu.getPhim().getNgayPhatHanh();
        LocalDate ngayChieu = suatChieu.getNgayChieu();
        
        if (ngayPhatHanh.isAfter(ngayChieu)) {
            throw new BadRequestException(
                "Không thể đặt vé cho suất chiếu trước ngày phát hành. " +
                "Suất chiếu ngày " + ngayChieu + " của phim '" + suatChieu.getPhim().getTenPhim() + 
                "' chưa được phép đặt vé vì phim chưa phát hành (ngày phát hành: " + ngayPhatHanh + ")."
            );
        }
    }
    
    // ========== END VALIDATION ==========
    
    // 2. Kiểm tra ghế đã được đặt trong suất chiếu chưa
    if (vePhimRepo.existsByGheNgoiAndSuatChieu(gheNgoi, suatChieu)) {
        throw new BadRequestException("Ghế này đã được đặt trong suất chiếu này");
    }
    
    // 3. Parse enum trạng thái
    TrangThaiVePhim trangThai;
    try {
        trangThai = TrangThaiVePhim.valueOf(dto.getTrangThai().toUpperCase());
    } catch (IllegalArgumentException e) {
        throw new BadRequestException("Trạng thái vé không hợp lệ");
    }
    
    // 4. Gọi native insert
    vePhimRepo.insertVePhimNative(
            gheNgoi.getIdGheNgoi(),
            dto.getGiaVe(),
            hoaDon.getIdHoaDon(),
            khachHang.getIdKhachHang(),
            java.sql.Date.valueOf(dto.getNgayDat()),
            nhanVien.getIdNhanVien(),
            phim.getIdPhim(),
            suatChieu.getIdSuatChieu(),
            phongChieu.getIdPhongChieu(),
            trangThai.name()
    );
    
    // 5. Trả lại entity
    CinemaTicket vePhim = new CinemaTicket();
    vePhim.setGiaVe(dto.getGiaVe());
    vePhim.setNgayDat(dto.getNgayDat());
    vePhim.setGheNgoi(gheNgoi);
    vePhim.setPhim(phim);
    vePhim.setSuatChieu(suatChieu);
    vePhim.setNhanVien(nhanVien);
    vePhim.setHoaDon(hoaDon);
    vePhim.setKhachHang(khachHang);
    vePhim.setPhongChieu(phongChieu);
    vePhim.setTrangThai(trangThai);
    
    return modelMapper.map(vePhim, CinemaTicketResponseDto.class);
}

// ========== THÊM HELPER METHOD ==========

/**
 * Kiểm tra xem có thể đặt vé cho phim không
 * @param phim Phim cần kiểm tra
 * @param ngayChieu Ngày chiếu
 * @return true nếu có thể đặt vé, false nếu không
 */
private boolean canBookMovie(Movie phim, LocalDate ngayChieu) {
    // Phim ĐANG_CHIẾU luôn có thể đặt vé
    if (phim.getTrangThai() == TrangThaiPhim.DANG_CHIEU) {
        return true;
    }
    
    // Phim SẮP_CHIẾU chỉ có thể đặt vé từ ngày phát hành
    if (phim.getTrangThai() == TrangThaiPhim.SAP_CHIEU) {
        LocalDate ngayPhatHanh = phim.getNgayPhatHanh();
        return !ngayPhatHanh.isAfter(ngayChieu);
    }
    
    // Phim NGỪNG_CHIẾU và HOÀN_THÀNH không thể đặt vé
    return false;
}

/**
 * Lấy thông báo lỗi chi tiết cho phim SẮP_CHIẾU
 * @param phim Phim SẮP_CHIẾU
 * @param ngayChieu Ngày chiếu
 * @return Thông báo lỗi
 */
private String getSapChieuErrorMessage(Movie phim, LocalDate ngayChieu) {
    LocalDate ngayPhatHanh = phim.getNgayPhatHanh();
    
    if (ngayPhatHanh.isAfter(ngayChieu)) {
        return String.format(
            "Không thể đặt vé cho phim chưa phát hành. " +
            "Phim '%s' sẽ phát hành vào ngày %s. " +
            "Vui lòng quay lại sau ngày phát hành để đặt vé.",
            phim.getTenPhim(),
            ngayPhatHanh
        );
    }
    
    return "Không thể đặt vé cho phim này.";
}

