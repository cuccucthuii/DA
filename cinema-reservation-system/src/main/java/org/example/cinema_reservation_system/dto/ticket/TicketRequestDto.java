package org.example.cinema_reservation_system.dto.ticket;

import lombok.Data;

import java.util.List;

@Data
public class TicketRequestDto {
    private Integer suatChieuId;
    private Integer khachHangId;
    private List<Integer> gheIds;
}
