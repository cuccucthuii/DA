package org.example.cinema_reservation_system.controller.TicketBooking;

import lombok.RequiredArgsConstructor;
import org.example.cinema_reservation_system.dto.ticket.TicketRequestDto;
import org.example.cinema_reservation_system.service.ticket.TicketService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/bookings")
@RequiredArgsConstructor
public class TicketController {
    private final TicketService ticketService;

    // API khách hàng chọn ghế
    @PostMapping("/reserve")
    public ResponseEntity<?> reserveSeat(@RequestBody TicketRequestDto request) {
        try {
            ticketService.datVe(
                    request.getSuatChieuId(),
                    request.getKhachHangId(),
                    request.getGheIds()
            );
            return ResponseEntity.ok("Đặt giữ ghế thành công!");
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}
