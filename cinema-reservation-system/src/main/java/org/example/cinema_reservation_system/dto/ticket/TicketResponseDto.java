package org.example.cinema_reservation_system.dto.ticket;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class TicketResponseDto {
    private Integer idVePhim;
    private BigDecimal giaVe;
    private String trangThai;
}