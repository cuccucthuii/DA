package org.example.cinema_reservation_system.service.payment;

import jakarta.servlet.http.HttpServletRequest;

import java.io.UnsupportedEncodingException;

public interface VNPayService {

    String createPaymentUrl(Integer idHoaDon, String ip, String baseUrl) throws UnsupportedEncodingException;

    int orderReturn(HttpServletRequest request);
}