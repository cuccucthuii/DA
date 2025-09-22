package org.example.cinema_reservation_system.service.utility;

import org.example.cinema_reservation_system.dto.invoicedto.InvoiceDto;
import org.example.cinema_reservation_system.dto.invoicedto.InvoiceRequestDto;
import org.example.cinema_reservation_system.dto.invoicedto.InvoiceResponseDto;
import org.example.cinema_reservation_system.entity.Invoice;

import java.util.List;

public interface InvoiceService {
    List<InvoiceDto> getAllHoaDon();
    InvoiceResponseDto createHoaDon(InvoiceRequestDto request);
}
