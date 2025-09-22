# Hướng dẫn API Sơ Đồ Ghế (Seat Layout API)

## Tổng quan
API sơ đồ ghế cung cấp các endpoint để lấy thông tin layout ghế, giá vé và trạng thái ghế cho việc triển khai sơ đồ ghế ở Frontend.

## Các API Endpoints

### 1. Lấy Layout Ghế Cho Suất Chiếu
```
GET /api/seat-layout/showtime/{showTimeId}
```

**Response:**
```json
{
  "showTimeId": 123,
  "roomId": 1,
  "roomName": "Phòng 1",
  "cinemaName": "Dev Cinemas Xuân Thủy",
  "totalRows": 10,
  "totalColumns": 8,
  "movieTitle": "Nhà Bà Nữ",
  "showDate": "2025-09-25",
  "showTime": "14:00:00",
  "priceBySeatType": {
    "THUONG": 50000.00,
    "VIP": 80000.00,
    "COUPLE": 120000.00
  },
  "seats": [
    {
      "seatId": 1,
      "seatName": "A1",
      "row": 1,
      "column": 1,
      "seatType": "THUONG",
      "status": "CON_TRONG",
      "price": 50000.00,
      "available": true,
      "selectable": true,
      "holdToken": null,
      "holdUntil": null
    },
    {
      "seatId": 2,
      "seatName": "A2",
      "row": 1,
      "column": 2,
      "seatType": "THUONG",
      "status": "DA_DAT",
      "price": 50000.00,
      "available": false,
      "selectable": false,
      "holdToken": null,
      "holdUntil": null
    }
  ]
}
```

### 2. Lấy Layout Ghế Cho Phòng Chiếu
```
GET /api/seat-layout/room/{roomId}
```

**Response:** Tương tự như trên nhưng không có thông tin booking

### 3. Lấy Thông Tin Giá Vé Cho Ghế
```
GET /api/seat-layout/seat/{seatId}/price
```

**Response:**
```json
{
  "seatId": 1,
  "seatName": "A1",
  "seatType": "THUONG",
  "basePrice": 50000.00,
  "discountAmount": 0.00,
  "finalPrice": 50000.00,
  "discountReason": null
}
```

### 4. Tính Tổng Giá Vé
```
POST /api/seat-layout/calculate-total
Content-Type: application/json

{
  "showTimeId": 123,
  "seatIds": [1, 2, 3],
  "appliedVouchers": [],
  "appliedPromotions": []
}
```

**Response:**
```json
{
  "subtotal": 150000.00,
  "totalDiscount": 0.00,
  "totalPrice": 150000.00,
  "breakdown": [
    {
      "seatId": 1,
      "seatName": "A1",
      "seatType": "THUONG",
      "basePrice": 50000.00,
      "discountAmount": 0.00,
      "finalPrice": 50000.00,
      "discountReason": null
    }
  ],
  "appliedDiscounts": []
}
```

### 5. Lấy Ghế Theo Trạng Thái
```
GET /api/seat-layout/showtime/{showTimeId}/seats/status/{status}
```

**Status values:**
- `CON_TRONG`: Ghế trống
- `DA_DAT`: Ghế đã đặt
- `DANG_SU_DUNG`: Ghế đang sử dụng
- `HELD`: Ghế đang được giữ

## Cách Sử Dụng Cho Frontend

### 1. Lấy Layout Ghế
```javascript
// Lấy layout ghế cho suất chiếu
const response = await fetch(`/api/seat-layout/showtime/${showTimeId}`);
const layout = await response.json();

// Render sơ đồ ghế
renderSeatLayout(layout);
```

### 2. Xử Lý Chọn Ghế
```javascript
// Khi user chọn ghế
const selectedSeats = [1, 2, 3];

// Tính tổng giá
const priceResponse = await fetch('/api/seat-layout/calculate-total', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    showTimeId: showTimeId,
    seatIds: selectedSeats
  })
});

const totalPrice = await priceResponse.json();
console.log('Tổng giá:', totalPrice.totalPrice);
```

### 3. Render Sơ Đồ Ghế
```javascript
function renderSeatLayout(layout) {
  const container = document.getElementById('seat-layout');
  
  // Tạo grid layout
  container.style.display = 'grid';
  container.style.gridTemplateColumns = `repeat(${layout.totalColumns}, 1fr)`;
  container.style.gridTemplateRows = `repeat(${layout.totalRows}, 1fr)`;
  
  // Render từng ghế
  layout.seats.forEach(seat => {
    const seatElement = document.createElement('div');
    seatElement.className = `seat ${seat.seatType.toLowerCase()} ${seat.status.toLowerCase()}`;
    seatElement.textContent = seat.seatName;
    seatElement.dataset.seatId = seat.seatId;
    seatElement.dataset.price = seat.price;
    
    if (seat.available) {
      seatElement.addEventListener('click', () => selectSeat(seat));
    }
    
    container.appendChild(seatElement);
  });
}
```

## CSS Styling

```css
.seat {
  width: 40px;
  height: 40px;
  border: 1px solid #ccc;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  margin: 2px;
  border-radius: 4px;
}

.seat.thuong {
  background-color: #f0f0f0;
}

.seat.vip {
  background-color: #ffd700;
}

.seat.couple {
  background-color: #ff69b4;
}

.seat.con_trong {
  background-color: #90ee90;
}

.seat.da_dat {
  background-color: #ff6b6b;
  cursor: not-allowed;
}

.seat.held {
  background-color: #ffa500;
}

.seat.selected {
  background-color: #4caf50;
  border: 2px solid #2e7d32;
}
```

## Lưu Ý

1. **Trạng thái ghế:**
   - `CON_TRONG`: Có thể chọn
   - `DA_DAT`: Đã được đặt, không thể chọn
   - `HELD`: Đang được giữ tạm thời
   - `DANG_SU_DUNG`: Đang được sử dụng

2. **Giá vé:**
   - Giá mặc định: Thường 50k, VIP 80k, Đôi 120k
   - Có thể áp dụng khuyến mãi và voucher

3. **Performance:**
   - API được tối ưu để trả về dữ liệu nhanh
   - Có thể cache layout ghế ở Frontend

4. **Error Handling:**
   - Tất cả API đều trả về HTTP status code phù hợp
   - Có thông báo lỗi chi tiết trong response

