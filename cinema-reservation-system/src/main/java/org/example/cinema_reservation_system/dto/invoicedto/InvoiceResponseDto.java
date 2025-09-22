package org.example.cinema_reservation_system.dto.invoicedto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.example.cinema_reservation_system.dto.ticket.TicketResponseDto;

import java.math.BigDecimal;
import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class InvoiceResponseDto {
    private Integer idHoaDon;
    private BigDecimal tongTien;
    private String trangThai;
    private List<TicketResponseDto> veList;
}
