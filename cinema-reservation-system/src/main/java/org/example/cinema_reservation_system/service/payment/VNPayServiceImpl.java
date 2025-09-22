package org.example.cinema_reservation_system.service.payment;

import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.example.cinema_reservation_system.config.VNPayConfig;
import org.example.cinema_reservation_system.entity.Invoice;
import org.example.cinema_reservation_system.repository.invoice.InvoiceRepository;
import org.example.cinema_reservation_system.utils.enums.TrangThaiHoaDon;
import org.springframework.stereotype.Service;

import java.io.UnsupportedEncodingException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.*;

@Service
@RequiredArgsConstructor
public class VNPayServiceImpl implements VNPayService {

    private final InvoiceRepository invoiceRepository;

    @Override
    public String createPaymentUrl(Integer idHoaDon, String ip, String baseUrl) throws UnsupportedEncodingException {
        Invoice hoaDon = invoiceRepository.findById(idHoaDon)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy hóa đơn với ID: " + idHoaDon));

        if (hoaDon.getTongTien() == null || hoaDon.getTongTien().compareTo(BigDecimal.ZERO) <= 0) {
            throw new RuntimeException("Tổng tiền không hợp lệ cho hóa đơn ID: " + idHoaDon);
        }

        String vnp_Version = "2.1.0";
        String vnp_Command = "pay";
        String vnp_TxnRef = VNPayConfig.getRandomNumber(8);
        String vnp_TmnCode = VNPayConfig.vnp_TmnCode;
        long amount = hoaDon.getTongTien().multiply(BigDecimal.valueOf(100)).longValue();
        String vnp_Amount = String.valueOf(amount);
        String vnp_IpAddr = ip;
        String vnp_CurrCode = "VND";

        Map<String, String> vnp_Params = new HashMap<>();
        vnp_Params.put("vnp_Version", vnp_Version);
        vnp_Params.put("vnp_Command", vnp_Command);
        vnp_Params.put("vnp_TmnCode", vnp_TmnCode);
        vnp_Params.put("vnp_Amount", vnp_Amount);
        vnp_Params.put("vnp_CurrCode", vnp_CurrCode);
        vnp_Params.put("vnp_TxnRef", vnp_TxnRef);
        vnp_Params.put("vnp_OrderInfo", "Thanh toan don hang:" + vnp_TxnRef);
        vnp_Params.put("vnp_OrderType", "other");
        vnp_Params.put("vnp_Locale", "vn");
        vnp_Params.put("vnp_ReturnUrl", baseUrl + VNPayConfig.vnp_Returnurl);
        vnp_Params.put("vnp_IpAddr", vnp_IpAddr);

        Calendar cld = Calendar.getInstance(TimeZone.getTimeZone("Etc/GMT+7"));
        SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
        String vnp_CreateDate = formatter.format(cld.getTime());
        vnp_Params.put("vnp_CreateDate", vnp_CreateDate);

        // SỬA LỖI Ở ĐÂY: Calendar.MINUTE thay vì Calendar.MINUTES
        cld.add(Calendar.MINUTE, 15);
        String vnp_ExpireDate = formatter.format(cld.getTime());
        vnp_Params.put("vnp_ExpireDate", vnp_ExpireDate);

        //Build data to hash
        List fieldNames = new ArrayList(vnp_Params.keySet());
        Collections.sort(fieldNames);
        StringBuilder hashData = new StringBuilder();
        StringBuilder query = new StringBuilder();
        Iterator itr = fieldNames.iterator();
        while (itr.hasNext()) {
            String fieldName = (String) itr.next();
            String fieldValue = vnp_Params.get(fieldName);
            if ((fieldValue != null) && (fieldValue.length() > 0)) {
                //Build hash data
                hashData.append(fieldName);
                hashData.append('=');
                hashData.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
                //Build query
                query.append(URLEncoder.encode(fieldName, StandardCharsets.US_ASCII.toString()));
                query.append('=');
                query.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
                if (itr.hasNext()) {
                    query.append('&');
                    hashData.append('&');
                }
            }
        }

        String queryUrl = query.toString();
        String vnp_SecureHash = VNPayConfig.hmacSHA512(VNPayConfig.vnp_HashSecret, hashData.toString());
        queryUrl += "&vnp_SecureHash=" + vnp_SecureHash;

        String paymentUrl = VNPayConfig.vnp_PayUrl + "?" + queryUrl;

        // DEBUG: In ra tất cả thông tin
        System.out.println("=== VNPay DEBUG INFO ===");
        System.out.println("vnp_TmnCode: " + vnp_TmnCode);
        System.out.println("vnp_Amount: " + vnp_Amount);
        System.out.println("vnp_TxnRef: " + vnp_TxnRef);
        System.out.println("vnp_OrderInfo: " + "Thanh toan don hang:" + vnp_TxnRef);
        System.out.println("Hash Data: " + hashData.toString());
        System.out.println("Secure Hash: " + vnp_SecureHash);
        System.out.println("Full URL: " + paymentUrl);
        System.out.println("========================");

        // Cập nhật maGiaoDichVNPay
        hoaDon.setMaGiaoDich(vnp_TxnRef);
        invoiceRepository.save(hoaDon);

        return paymentUrl;
    }

    @Override
    public int orderReturn(HttpServletRequest request) {
        try {
            // Lấy RAW query string từ request
            String queryString = request.getQueryString();
            System.out.println("VNPay Return RAW Query String: " + queryString);

            if (queryString == null || queryString.isEmpty()) {
                System.out.println("VNPay Empty query string");
                return -1;
            }

            String[] pairs = queryString.split("&");
            Map<String, String> params = new HashMap<>();
            String receivedHash = null;

            for (String pair : pairs) {
                String[] keyValue = pair.split("=", 2);
                if (keyValue.length == 2) {
                    String key = keyValue[0];
                    String value = keyValue[1];

                    if ("vnp_SecureHash".equals(key)) {
                        receivedHash = value;
                    } else if (!"vnp_SecureHashType".equals(key)) {
                        params.put(key, value);
                    }
                }
            }

            System.out.println("VNPay Return Parameters without hash: " + params);
            System.out.println("VNPay Return Received Hash: " + receivedHash);

            // Tính toán hash từ parameters
            String calculatedHash = VNPayConfig.hashAllFields(params);
            System.out.println("VNPay Return Calculated Hash: " + calculatedHash);
            System.out.println("VNPay Return Hash Match: " + calculatedHash.equals(receivedHash));

            if (calculatedHash != null && calculatedHash.equals(receivedHash)) {
                String transactionStatus = request.getParameter("vnp_TransactionStatus");
                System.out.println("📊 [VNPay Return] Transaction Status: " + transactionStatus);

                if ("00".equals(transactionStatus)) {
                    String txnRef = request.getParameter("vnp_TxnRef");
                    System.out.println("VNPay Transaction successful, Ref: " + txnRef);

                    if (txnRef != null) {
                        Optional<Invoice> optionalHoaDon = invoiceRepository.findByMaGiaoDich(txnRef);
                        if (optionalHoaDon.isPresent()) {
                            Invoice hoaDon = optionalHoaDon.get();
                            hoaDon.setTrangThai(TrangThaiHoaDon.DA_THANH_TOAN);
                            hoaDon.setTrangThaiThanhToan("THANH_CONG");
                            invoiceRepository.save(hoaDon);
                            System.out.println("VNPay Hóa đơn " + hoaDon.getIdHoaDon() + " đã được cập nhật thành DA_THANH_TOAN");
                            return 1;
                        } else {
                            System.out.println("VNPay Không tìm thấy hóa đơn với mã giao dịch: " + txnRef);
                            return 0;
                        }
                    }
                    return 0;
                } else {
                    System.out.println("VNPay Transaction failed with status: " + transactionStatus);
                    return 0;
                }
            } else {
                System.out.println("VNPay Invalid signature!");
                return -1;
            }
        } catch (Exception e) {
            System.out.println("VNPay Error processing return: " + e.getMessage());
            e.printStackTrace();
            return -1;
        }
    }
}