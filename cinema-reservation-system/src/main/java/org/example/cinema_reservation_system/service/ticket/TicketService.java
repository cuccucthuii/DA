package org.example.cinema_reservation_system.service.ticket;

import org.example.cinema_reservation_system.entity.CinemaTicket;

import java.util.List;

public interface TicketService {
    List<CinemaTicket> datVe(Integer suatChieuId, Integer khachHangId, List<Integer> gheIds);
}
