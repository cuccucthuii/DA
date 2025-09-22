package org.example.cinema_reservation_system.repository.ticket;

import org.example.cinema_reservation_system.entity.CinemaTicket;
import org.example.cinema_reservation_system.entity.Seat;
import org.example.cinema_reservation_system.entity.ShowTime;
import org.example.cinema_reservation_system.utils.enums.TrangThaiVePhim;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TicketRepository extends JpaRepository<CinemaTicket, Integer> {
    // Tìm vé theo id suất chiếu + list ghế + trạng thái
    List<CinemaTicket> findBySuatChieu_IdSuatChieuAndGheNgoi_IdGheNgoiInAndTrangThaiIn(
            Integer suatChieuId,
            List<Integer> gheIds,
            List<TrangThaiVePhim> trangThais
    );

    // Check tồn tại vé
    boolean existsBySuatChieuAndGheNgoiAndTrangThaiIn(
            ShowTime suatChieu,
            Seat gheNgoi,
            List<TrangThaiVePhim> trangThais
    );

    List<CinemaTicket> findAllByIdVePhimIn(List<Integer> ids);
}
