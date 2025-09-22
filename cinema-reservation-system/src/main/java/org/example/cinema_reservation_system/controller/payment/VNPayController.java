package org.example.cinema_reservation_system.controller.payment;

import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.example.cinema_reservation_system.config.VNPayConfig;
import org.example.cinema_reservation_system.repository.invoice.InvoiceRepository;
import org.example.cinema_reservation_system.service.payment.VNPayService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.UnsupportedEncodingException;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/vnpay")
@CrossOrigin(origins = {"http://localhost:5173", "http://localhost:3000"})
public class VNPayController {

    private final VNPayService vnPayService;
    private final InvoiceRepository invoiceRepository;

    @GetMapping("/create")
    public ResponseEntity<String> createUrl(@RequestParam Integer idHoaDon, HttpServletRequest request) throws UnsupportedEncodingException {
        String baseUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort();
        String ip = VNPayConfig.getIpAddress(request);

        String url = vnPayService.createPaymentUrl(idHoaDon, ip, baseUrl);
        return ResponseEntity.ok(url);
    }

    @GetMapping("/return")
    public ResponseEntity<?> paymentReturn(HttpServletRequest request) {
        int result = vnPayService.orderReturn(request);

        // Lấy thông tin từ request để hiển thị cho người dùng
        String transactionStatus = request.getParameter("vnp_TransactionStatus");
        String amount = request.getParameter("vnp_Amount");
        String orderInfo = request.getParameter("vnp_OrderInfo");
        String transactionNo = request.getParameter("vnp_TransactionNo");
        String bankCode = request.getParameter("vnp_BankCode");

        Map<String, Object> response = new HashMap<>();
        response.put("code", result);
        response.put("message", result == 1 ? "Thanh toán thành công" :
                result == 0 ? "Thanh toán thất bại" : "Giao dịch không hợp lệ");
        response.put("transactionStatus", transactionStatus);
        response.put("amount", amount);
        response.put("orderInfo", orderInfo);
        response.put("transactionNo", transactionNo);
        response.put("bankCode", bankCode);

        if (result == 1) {
            return ResponseEntity.ok(response);
        } else if (result == 0) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(response);
        } else {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(response);
        }
    }

//    @GetMapping("/test-config")
//    public ResponseEntity<String> testConfig() {
//        String testData = "test123";
//        String hash = VNPayConfig.hmacSHA512(VNPayConfig.vnp_HashSecret, testData);
//
//        return ResponseEntity.ok("TmnCode: " + VNPayConfig.vnp_TmnCode +
//                "\nHashSecret: " + VNPayConfig.vnp_HashSecret +
//                "\nTest Hash: " + hash);
//    }
//
//    @GetMapping("/test-vnpay-params")
//    public ResponseEntity<Map<String, String>> testVnpayParams(HttpServletRequest request) throws UnsupportedEncodingException {
//        Map<String, String> debugInfo = new HashMap<>();
//
//        // Test với dữ liệu mẫu
//        String vnp_Version = "2.1.0";
//        String vnp_Command = "pay";
//        String vnp_TxnRef = VNPayConfig.getRandomNumber(8);
//        String vnp_TmnCode = VNPayConfig.vnp_TmnCode;
//        String vnp_Amount = "2000000"; // 10,000 VND
//        String vnp_IpAddr = "113.161.76.1";
//        String vnp_CurrCode = "VND";
//        String baseUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort();
//
//        Map<String, String> vnp_Params = new HashMap<>();
//        vnp_Params.put("vnp_Version", vnp_Version);
//        vnp_Params.put("vnp_Command", vnp_Command);
//        vnp_Params.put("vnp_TmnCode", vnp_TmnCode);
//        vnp_Params.put("vnp_Amount", vnp_Amount);
//        vnp_Params.put("vnp_CurrCode", vnp_CurrCode);
//        vnp_Params.put("vnp_TxnRef", vnp_TxnRef);
//        vnp_Params.put("vnp_OrderInfo", "Test order:" + vnp_TxnRef);
//        vnp_Params.put("vnp_OrderType", "other");
//        vnp_Params.put("vnp_Locale", "vn");
//        vnp_Params.put("vnp_ReturnUrl", baseUrl + VNPayConfig.vnp_Returnurl);
//        vnp_Params.put("vnp_IpAddr", vnp_IpAddr);
//
//        Calendar cld = Calendar.getInstance(TimeZone.getTimeZone("Etc/GMT+7"));
//        SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
//        String vnp_CreateDate = formatter.format(cld.getTime());
//        vnp_Params.put("vnp_CreateDate", vnp_CreateDate);
//
//        cld.add(Calendar.MINUTE, 15);
//        String vnp_ExpireDate = formatter.format(cld.getTime());
//        vnp_Params.put("vnp_ExpireDate", vnp_ExpireDate);
//
//        // Build hash data
//        List fieldNames = new ArrayList(vnp_Params.keySet());
//        Collections.sort(fieldNames);
//        StringBuilder hashData = new StringBuilder();
//        StringBuilder query = new StringBuilder();
//        Iterator itr = fieldNames.iterator();
//        while (itr.hasNext()) {
//            String fieldName = (String) itr.next();
//            String fieldValue = vnp_Params.get(fieldName);
//            if ((fieldValue != null) && (fieldValue.length() > 0)) {
//                hashData.append(fieldName);
//                hashData.append('=');
//                hashData.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
//                query.append(URLEncoder.encode(fieldName, StandardCharsets.US_ASCII.toString()));
//                query.append('=');
//                query.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII.toString()));
//                if (itr.hasNext()) {
//                    query.append('&');
//                    hashData.append('&');
//                }
//            }
//        }
//
//        String queryUrl = query.toString();
//        String vnp_SecureHash = VNPayConfig.hmacSHA512(VNPayConfig.vnp_HashSecret, hashData.toString());
//        queryUrl += "&vnp_SecureHash=" + vnp_SecureHash;
//
//        String paymentUrl = VNPayConfig.vnp_PayUrl + "?" + queryUrl;
//
//        debugInfo.put("vnp_TmnCode", vnp_TmnCode);
//        debugInfo.put("vnp_Amount", vnp_Amount);
//        debugInfo.put("vnp_TxnRef", vnp_TxnRef);
//        debugInfo.put("hashData", hashData.toString());
//        debugInfo.put("vnp_SecureHash", vnp_SecureHash);
//        debugInfo.put("paymentUrl", paymentUrl);
//
//        return ResponseEntity.ok(debugInfo);
//    }
//
//    // Thêm endpoint để manual update hóa đơn thành công
//    @PostMapping("/manual-update-success")
//    public ResponseEntity<String> manualUpdateSuccess(@RequestParam String maGiaoDich) {
//        Optional<Invoice> optionalHoaDon = invoiceRepository.findByMaGiaoDichVNPay(maGiaoDich);
//        if (optionalHoaDon.isPresent()) {
//            Invoice hoaDon = optionalHoaDon.get();
//            hoaDon.setTrangThai(TrangThaiHoaDon.DA_THANH_TOAN);
//            hoaDon.setTrangThaiThanhToan("THANH_CONG");
//            invoiceRepository.save(hoaDon);
//            return ResponseEntity.ok("Hóa đơn " + hoaDon.getIdHoaDon() + " đã được manual update thành công");
//        }
//        return ResponseEntity.badRequest().body("Không tìm thấy hóa đơn với mã giao dịch: " + maGiaoDich);
//    }
//
//    @GetMapping("/test-hash-manual")
//    public ResponseEntity<String> testHashManual(@RequestParam String rawData) {
//        try {
//            // Parse raw query string
//            String[] pairs = rawData.split("&");
//            Map<String, String> params = new HashMap<>();
//
//            for (String pair : pairs) {
//                String[] keyValue = pair.split("=", 2);
//                if (keyValue.length == 2) {
//                    String key = keyValue[0];
//                    String value = keyValue[1];
//                    if (!"vnp_SecureHash".equals(key) && !"vnp_SecureHashType".equals(key)) {
//                        params.put(key, value);
//                    }
//                }
//            }
//
//            String calculatedHash = VNPayConfig.hashAllFields(params);
//            return ResponseEntity.ok("Calculated Hash: " + calculatedHash);
//
//        } catch (Exception e) {
//            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
//        }
//    }
}