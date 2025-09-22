# Tích hợp API Booking Ghế Ngồi

## Tổng quan

Đã tích hợp đầy đủ hệ thống booking ghế ngồi với các API endpoints mới theo yêu cầu:

1. **Hiển thị sơ đồ ghế**: `GET /api/seat-layout/showtime/{showTimeId}`
2. **User chọn ghế**: Validate với `available: true`
3. **Tính giá**: `POST /api/seat-layout/calculate-total`
4. **Giữ ghế**: `POST /api/seat-selection/hold`
5. **Thanh toán**: Xử lý payment
6. **Xác nhận**: `POST /api/seat-selection/confirm`

## Cấu trúc API

### 1. **Seat Layout Service** (`src/services/seatLayoutService.js`)

```javascript
// Hiển thị sơ đồ ghế
export async function getSeatLayout(showTimeId)

// Tính giá tổng
export async function calculateTotal(seatData)

// Giữ ghế
export async function holdSeats(seatSelectionData)

// Xác nhận đặt ghế
export async function confirmSeatSelection(confirmationData)

// Hủy giữ ghế
export async function releaseSeats(seatSelectionData)

// Lấy thông tin ghế đã đặt
export async function getBookedSeats(showTimeId)
```

### 2. **Payment Modal** (`src/components/PaymentModal.vue`)

- Modal thanh toán với 3 phương thức: MoMo, VNPay, Tiền mặt
- UI đẹp với gradient và animation
- Xử lý payment flow hoàn chỉnh

## Flow Booking Mới

### **Bước 1: Chọn phim, rạp, ngày**
- Người dùng chọn phim, rạp, ngày
- Nhấn "📅 Xem lịch chiếu và chọn suất"

### **Bước 2: Chọn suất chiếu**
- Chuyển đến trang showtimes
- Chọn suất chiếu → Chuyển thẳng đến chọn ghế

### **Bước 3: Chọn ghế (Tích hợp API)**
1. **Load sơ đồ ghế**: `GET /api/seat-layout/showtime/{showTimeId}`
   ```javascript
   const layoutData = await getSeatLayout(route.query.scheduleId)
   seatLayout.value = layoutData
   seatRows.value = layoutData.rows
   seatCols.value = layoutData.columns
   bookedSeats.value = layoutData.bookedSeats
   seatPrice.value = layoutData.seatPrice
   ```

2. **Chọn ghế với validation**: `POST /api/seat-layout/calculate-total`
   ```javascript
   const validationData = {
     showTimeId: route.query.scheduleId,
     selectedSeats: newSelectedSeats
   }
   const result = await calculateTotal(validationData)
   ```

3. **Hiển thị loading state** khi tải sơ đồ ghế

### **Bước 4: Thông tin khách hàng**
- Nhập thông tin khách hàng
- Nhấn "Xác nhận đặt vé"

### **Bước 5: Giữ ghế**
- **Giữ ghế**: `POST /api/seat-selection/hold`
  ```javascript
  const holdData = {
    showTimeId: route.query.scheduleId,
    selectedSeats: selectedSeats.value,
    customerInfo: customer.value
  }
  const result = await holdSeats(holdData)
  seatHoldId.value = result.holdId
  ```

### **Bước 6: Thanh toán**
- Mở PaymentModal
- Chọn phương thức thanh toán (MoMo, VNPay, Tiền mặt)
- Xử lý payment

### **Bước 7: Xác nhận**
- **Xác nhận đặt ghế**: `POST /api/seat-selection/confirm`
  ```javascript
  const confirmationData = {
    holdId: seatHoldId.value,
    paymentInfo: {
      method: paymentData.method,
      amount: paymentData.amount,
      transactionId: `TXN_${Date.now()}`
    }
  }
  const result = await confirmSeatSelection(confirmationData)
  ```

## Cấu trúc dữ liệu API

### **GET /api/seat-layout/showtime/{showTimeId}**
```json
{
  "rows": ["A", "B", "C", "D", "E"],
  "columns": [1, 2, 3, 4, 5, 6, 7, 8],
  "bookedSeats": ["A2", "A3", "B5"],
  "seatPrice": 75000,
  "showTimeId": "24083"
}
```

### **POST /api/seat-layout/calculate-total**
```json
// Request
{
  "showTimeId": "24083",
  "selectedSeats": ["A1", "A4", "B2"]
}

// Response
{
  "valid": true,
  "totalPrice": 225000,
  "seatDetails": [
    { "seat": "A1", "price": 75000, "available": true },
    { "seat": "A4", "price": 75000, "available": true },
    { "seat": "B2", "price": 75000, "available": true }
  ]
}
```

### **POST /api/seat-selection/hold**
```json
// Request
{
  "showTimeId": "24083",
  "selectedSeats": ["A1", "A4", "B2"],
  "customerInfo": {
    "name": "Nguyễn Văn A",
    "phone": "0123456789",
    "email": "user@example.com"
  }
}

// Response
{
  "holdId": "HOLD_123456789",
  "expiresAt": "2025-01-21T10:30:00Z",
  "status": "held"
}
```

### **POST /api/seat-selection/confirm**
```json
// Request
{
  "holdId": "HOLD_123456789",
  "paymentInfo": {
    "method": "momo",
    "amount": 225000,
    "transactionId": "TXN_1737364800000"
  }
}

// Response
{
  "bookingId": "BOOK_987654321",
  "status": "confirmed",
  "tickets": [
    {
      "ticketId": "TICKET_001",
      "seat": "A1",
      "price": 75000
    }
  ]
}
```

## Tính năng mới

### ✅ **Loading States**
- Hiển thị spinner khi tải sơ đồ ghế
- Loading state cho các API calls

### ✅ **Error Handling**
- Xử lý lỗi API với toast notifications
- Validation ghế với API
- Fallback khi API không khả dụng

### ✅ **Payment Integration**
- PaymentModal với 3 phương thức thanh toán
- UI đẹp với gradient và animation
- Xử lý payment flow hoàn chỉnh

### ✅ **Real-time Validation**
- Validate ghế với API khi chọn
- Tính giá real-time
- Cập nhật UI ngay lập tức

### ✅ **State Management**
- Quản lý trạng thái ghế đã chọn
- Lưu holdId để xác nhận sau
- Reset state khi hoàn thành

## Cải tiến UX

### **Trước đây:**
- Sơ đồ ghế tĩnh
- Không validate với backend
- Không có payment flow
- Không giữ ghế

### **Bây giờ:**
- Sơ đồ ghế từ API
- Validate real-time với backend
- Payment flow hoàn chỉnh
- Giữ ghế trước khi thanh toán
- Loading states và error handling

## Testing

### **Test Cases**
1. ✅ Load sơ đồ ghế từ API
2. ✅ Chọn ghế với validation
3. ✅ Tính giá real-time
4. ✅ Giữ ghế thành công
5. ✅ Payment flow hoàn chỉnh
6. ✅ Xác nhận đặt ghế
7. ✅ Error handling cho tất cả API calls

### **Edge Cases**
- ✅ API không khả dụng
- ✅ Ghế đã được đặt bởi người khác
- ✅ Payment thất bại
- ✅ Timeout khi giữ ghế
- ✅ Network errors

## Kết luận

Hệ thống booking ghế ngồi đã được tích hợp đầy đủ với các API endpoints mới:

- **Hiệu suất cao**: Real-time validation và tính giá
- **UX tốt**: Loading states, error handling, payment flow
- **Bảo mật**: Giữ ghế trước khi thanh toán
- **Linh hoạt**: Hỗ trợ nhiều phương thức thanh toán
- **Scalable**: Dễ dàng thêm tính năng mới

Người dùng giờ đây có trải nghiệm booking mượt mà và an toàn với hệ thống API hoàn chỉnh!
