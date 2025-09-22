package org.example.cinema_reservation_system.service.ticket;

import lombok.RequiredArgsConstructor;
import org.example.cinema_reservation_system.entity.*;
import org.example.cinema_reservation_system.repository.customer.CustomerRepository;
import org.example.cinema_reservation_system.repository.seat.SeatRepository;
import org.example.cinema_reservation_system.repository.showtime.ShowTimeRepository;
import org.example.cinema_reservation_system.repository.ticket.TicketRepository;
import org.example.cinema_reservation_system.repository.useraccount.UserAccountRepository;
import org.example.cinema_reservation_system.utils.enums.TrangThaiVePhim;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@Service
@RequiredArgsConstructor
public class TicketServiceImpl implements TicketService {
    private final TicketRepository ticketRepository;
    private final SeatRepository seatRepository;
    private final CustomerRepository customerRepository;
    private final ShowTimeRepository showTimeRepository;

    @Override
    @Transactional
    public List<CinemaTicket> datVe(Integer suatChieuId, Integer khachHangId, List<Integer> gheIds) {
        if (gheIds == null || gheIds.isEmpty()) {
            throw new IllegalArgumentException("Danh sách ghế không được rỗng");
        }

        // --- 1. Kiểm tra nhanh ghế đã được đặt/bán chưa
        List<CinemaTicket> existing = ticketRepository
                .findBySuatChieu_IdSuatChieuAndGheNgoi_IdGheNgoiInAndTrangThaiIn(
                        suatChieuId,
                        gheIds,
                        Arrays.asList(TrangThaiVePhim.DA_DAT, TrangThaiVePhim.DA_SU_DUNG)
                );
        if (!existing.isEmpty()) {
            throw new RuntimeException("Một số ghế đã được đặt hoặc đã bán");
        }

        // --- 2. Load entity suất chiếu + khách hàng
        ShowTime st = showTimeRepository.findById(suatChieuId)
                .orElseThrow(() -> new RuntimeException("Suất chiếu không tồn tại"));

        Customer customer = customerRepository.findById(khachHangId)
                .orElseThrow(() -> new RuntimeException("Khách hàng không tồn tại"));

        List<CinemaTicket> reserved = new ArrayList<>();

        // --- 3. Với từng ghế trong danh sách
        for (Integer gheId : gheIds) {
            Seat seat = seatRepository.findById(gheId)
                    .orElseThrow(() -> new RuntimeException("Ghế không tồn tại: " + gheId));

            // Check ghế có đúng phòng chiếu của suất chiếu không
            if (seat.getPhongChieu() != null && st.getPhongChieu() != null
                    && !seat.getPhongChieu().getIdPhongChieu().equals(st.getPhongChieu().getIdPhongChieu())) {
                throw new RuntimeException("Ghế " + gheId + " không thuộc phòng của suất chiếu");
            }

            // Re-check trong DB (tránh race condition)
            boolean already = ticketRepository.existsBySuatChieuAndGheNgoiAndTrangThaiIn(
                    st,
                    seat,
                    Arrays.asList(TrangThaiVePhim.DA_DAT, TrangThaiVePhim.DA_SU_DUNG)
            );
            if (already) {
                throw new RuntimeException("Ghế đã được đặt/bán trước đó: " + gheId);
            }

//                Tạo vé mới
            CinemaTicket ve = new CinemaTicket();
            ve.setSuatChieu(st);
            ve.setKhachHang(customer);
            ve.setGheNgoi(seat);

// ✅ Set giá vé mặc định
            BigDecimal giaVe = BigDecimal.valueOf(30000); // mặc định ghế thường 30k
            if ("VIP".equalsIgnoreCase(seat.getLoaiGhe())) {
                giaVe = BigDecimal.valueOf(50000); // ghế VIP 50k
            }
            ve.setGiaVe(giaVe);
            // Lấy phim và phòng từ suất chiếu
            ve.setPhim(st.getPhim());
            ve.setPhongChieu(st.getPhongChieu());

            ve.setNgayDat(LocalDate.now());
            ve.setTrangThai(TrangThaiVePhim.DA_DAT);
            ve.setTrangThaiThanhToan("CHO_THANH_TOAN");
            ve.setExpireAt(Timestamp.from(Instant.now().plus(10, ChronoUnit.MINUTES)));

            // Sinh mã vé
            ve.setMaVe("VE" + String.format("%08d", ticketRepository.count() + 1));

            reserved.add(ve);
        }

        // --- 4. Lưu tất cả vé
        List<CinemaTicket> saved = ticketRepository.saveAll(reserved);

        // --- 5. Update số ghế trống trong suất chiếu
        st.setSoGheConTrong(Math.max(0, st.getSoGheConTrong() - saved.size()));
        showTimeRepository.save(st);

        return saved;
    }
}
