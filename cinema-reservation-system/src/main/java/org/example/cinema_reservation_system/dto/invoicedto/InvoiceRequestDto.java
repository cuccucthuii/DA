package org.example.cinema_reservation_system.dto.invoicedto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@AllArgsConstructor
@NoArgsConstructor
@Data
public class InvoiceRequestDto {
    private Integer idKhachHang;
    private String tenKhachHang;
    private String soDienThoai;
    private List<Integer> idVeList;
    private List<Integer> idComboList;
    private Integer idVoucher;
    private String ghiChu;
}
