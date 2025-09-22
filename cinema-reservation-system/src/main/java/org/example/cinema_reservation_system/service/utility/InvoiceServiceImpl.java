package org.example.cinema_reservation_system.service.utility;

import lombok.RequiredArgsConstructor;
import org.example.cinema_reservation_system.dto.invoicedto.InvoiceDto;
import org.example.cinema_reservation_system.dto.invoicedto.InvoiceRequestDto;
import org.example.cinema_reservation_system.dto.invoicedto.InvoiceResponseDto;
import org.example.cinema_reservation_system.dto.ticket.TicketResponseDto;
import org.example.cinema_reservation_system.entity.*;
import org.example.cinema_reservation_system.repository.combo.ComboRepository;
import org.example.cinema_reservation_system.repository.invoice.InvoiceRepository;
import org.example.cinema_reservation_system.repository.customer.CustomerRepository;
import org.example.cinema_reservation_system.repository.staff.StaffRepository;
import org.example.cinema_reservation_system.repository.ticket.TicketRepository;
import org.example.cinema_reservation_system.repository.voucher.VoucherRepository;
import org.example.cinema_reservation_system.service.utility.InvoiceService;
import org.example.cinema_reservation_system.utils.enums.TrangThaiHoaDon;
import org.example.cinema_reservation_system.utils.enums.TrangThaiVePhim;
import org.modelmapper.ModelMapper;
import org.modelmapper.TypeMap;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class InvoiceServiceImpl implements InvoiceService {

    private final InvoiceRepository hoaDonRepo;
    private final ModelMapper modelMapper;
    private final CustomerRepository khachHangRepo;
    private final StaffRepository nhanVienRepo;
    private final VoucherRepository voucherRepo;
    private final TicketRepository ticketRepo;
    private final ComboRepository comboRepo;

    @Override
    public List<InvoiceDto> getAllHoaDon() {
        return hoaDonRepo.findAll().stream()
                .map(hoaDon -> modelMapper.map(hoaDon, InvoiceDto.class))
                .collect(Collectors.toList());
    }

    @Override
    public InvoiceResponseDto createHoaDon(InvoiceRequestDto request) {
        // 1. Lấy danh sách vé
        List<CinemaTicket> veList = ticketRepo.findAllByIdVePhimIn(request.getIdVeList());

        // 2. Tính tổng tiền vé
        BigDecimal tongTien = veList.stream()
                .map(CinemaTicket::getGiaVe)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // 3. Cộng tiền combo nếu có
        if (request.getIdComboList() != null && !request.getIdComboList().isEmpty()) {
            List<FoodCombo> comboList = comboRepo.findAllByIdComboIn(request.getIdComboList());
            tongTien = tongTien.add(comboList.stream()
                    .map(FoodCombo::getGiaCombo)
                    .reduce(BigDecimal.ZERO, BigDecimal::add));
        }

        // 4. Giảm giá voucher nếu có
        Voucher voucher = null;
        if (request.getIdVoucher() != null) {
            voucher = voucherRepo.findById(request.getIdVoucher())
                    .orElseThrow(() -> new RuntimeException("Voucher not found"));
            tongTien = tongTien.subtract(voucher.getSoTienGiam());
        }

        // 5. Lấy Customer object
        Customer khachHang = khachHangRepo.findById(request.getIdKhachHang())
                .orElseThrow(() -> new RuntimeException("Customer not found"));

        // 6. Tạo hóa đơn mới
        Invoice hoaDon = new Invoice();
        hoaDon.setTenHoaDon("HD-" + System.currentTimeMillis());
        hoaDon.setKhachHang(khachHang);
        hoaDon.setTenKhachHang(request.getTenKhachHang());
        hoaDon.setSoDienThoai(request.getSoDienThoai());
        hoaDon.setTongTien(BigDecimal.valueOf(tongTien.doubleValue())); // BigDecimal -> Double
        hoaDon.setLoaiHoaDon("Online");
        hoaDon.setTrangThai(TrangThaiHoaDon.CHO_THANH_TOAN);
        hoaDon.setNgayDat(LocalDate.now());
        hoaDon.setGhiChu(request.getGhiChu());
        hoaDon.setVoucher(voucher);

        hoaDon = hoaDonRepo.save(hoaDon);

        for (CinemaTicket ve : veList) {
            ve.setHoaDon(hoaDon); // gán object Invoice
            ve.setTrangThai(TrangThaiVePhim.DA_DAT);
            ticketRepo.save(ve);
        }

        // 8. Build response
        List<TicketResponseDto> veResponses = veList.stream()
                .map(ve -> new TicketResponseDto(
                        ve.getIdVePhim(),
                        ve.getGiaVe(),
                        ve.getTrangThai().name() // enum -> String
                ))
                .toList();

        return new InvoiceResponseDto(
                hoaDon.getIdHoaDon(),
                tongTien, // BigDecimal vẫn ok cho DTO
                hoaDon.getTrangThai().name(), // enum -> String
                veResponses
        );
    }

//    @Override
//    public Invoice createHoaDon(Invoice hoaDon) {
//        // Bắt buộc phải đảm bảo các FK là object đầy đủ (not chỉ có ID)
//
//        // Lấy và set thông tin khách hàng
//        Customer kh = khachHangRepo.findById(hoaDon.getKhachHang().getIdKhachHang())
//                .orElseThrow(() -> new RuntimeException("Không tìm thấy khách hàng"));
//        hoaDon.setKhachHang(kh);
//        hoaDon.setTenKhachHang(kh.getTenKhachHang());
//        hoaDon.setSoDienThoai(kh.getSoDienThoaiKhachHang());
//
//        // Nhân viên
//        Staff nv = nhanVienRepo.findById(hoaDon.getNhanVien().getIdNhanVien())
//                .orElseThrow(() -> new RuntimeException("Không tìm thấy nhân viên"));
//        hoaDon.setNhanVien(nv);
//
//        // Voucher (có thể null)
//        if (hoaDon.getVoucher() != null && hoaDon.getVoucher().getIdVoucher() != null) {
//            Voucher voucher = voucherRepo.findById(hoaDon.getVoucher().getIdVoucher())
//                    .orElseThrow(() -> new RuntimeException("Không tìm thấy voucher"));
//            hoaDon.setVoucher(voucher);
//        } else {
//            hoaDon.setVoucher(null);
//        }
//
//        // Lưu và trả DTO
//        Invoice saved = hoaDonRepo.save(hoaDon);
//        return modelMapper.map(saved, Invoice.class);
//    }


}
