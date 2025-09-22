# Hệ thống Sơ đồ Ghế Động

## Tổng quan

Hệ thống sơ đồ ghế động được thiết kế để tự động tính toán và hiển thị sơ đồ ghế dựa trên thông tin thực tế của phòng chiếu, thay vì sử dụng dữ liệu cố định cứng.

## Công thức tính toán

### Diện tích trung bình mỗi ghế
```
Diện tích trung bình mỗi ghế = Tổng diện tích phòng / Tổng số ghế
```

### Tính toán kích thước phòng
- **Tỷ lệ phòng**: 16:9 (chuẩn rạp chiếu phim)
- **Chiều rộng phòng**: `√(diện tích × tỷ lệ)`
- **Chiều cao phòng**: `diện tích / chiều rộng`

### Tính toán kích thước ghế
- **Kích thước ghế**: `√(diện tích trung bình mỗi ghế)`
- **Số cột**: `Math.floor(chiều rộng / kích thước ghế)`
- **Số hàng**: `Math.floor(chiều cao / kích thước ghế)`

## API Endpoints

### 1. Lấy thông tin phòng chiếu
```
GET /api/rooms/showtime/{showTimeId}
```

**Response:**
```json
{
  "roomId": 1,
  "roomName": "Phòng 1",
  "area": 200,
  "totalSeats": 40,
  "roomType": "standard",
  "seatPrice": 75000
}
```

### 2. Lấy ghế đã đặt
```
GET /api/seat-layout/booked/{showTimeId}
```

**Response:**
```json
{
  "bookedSeats": ["A2", "A3", "B5", "C7", "D1"]
}
```

## Cấu trúc dữ liệu

### RoomInfo
```typescript
interface RoomInfo {
  roomId: number
  roomName: string
  area: number          // Diện tích phòng (m²)
  totalSeats: number    // Tổng số ghế
  roomType: string      // Loại phòng
  seatPrice: number     // Giá vé
}
```

### CalculatedLayout
```typescript
interface CalculatedLayout {
  rows: string[]        // ['A', 'B', 'C', ...]
  columns: number[]     // [1, 2, 3, ...]
  totalSeats: number    // Số ghế thực tế
  roomInfo: {
    area: number
    avgSeatArea: number
    seatSize: number
    roomWidth: number
    roomHeight: number
    aspectRatio: number
  }
}
```

## Xử lý lỗi và Fallback

### Khi API không khả dụng
- Sử dụng dữ liệu mẫu với phòng 200m², 40 ghế
- Hiển thị thông báo "Sử dụng dữ liệu mẫu (API chưa khả dụng)"
- Không có ghế nào được đánh dấu là "đã đặt"

### Khi lỗi validation ghế
- Cho phép chọn ghế mà không validate với API
- Tính giá trực tiếp: `số ghế × giá vé`
- Hiển thị thông báo tương ứng

## Tính năng mới

### 1. Thông tin phòng chiếu
Hiển thị thông tin chi tiết về phòng:
- Tên phòng
- Diện tích
- Tổng số ghế
- Giá vé

### 2. Sơ đồ ghế động
- Tự động tính toán số hàng/cột dựa trên diện tích
- Hiển thị đúng trạng thái ghế (đã đặt/chưa đặt)
- Responsive với kích thước phòng khác nhau

### 3. Xử lý lỗi thông minh
- Fallback data khi API lỗi
- Thông báo rõ ràng cho người dùng
- Vẫn cho phép đặt vé trong chế độ demo

## Ví dụ tính toán

### Phòng 200m², 40 ghế
```
Diện tích trung bình mỗi ghế = 200 / 40 = 5m²
Kích thước ghế = √5 ≈ 2.24m
Chiều rộng phòng = √(200 × 16/9) ≈ 18.86m
Chiều cao phòng = 200 / 18.86 ≈ 10.61m
Số cột = Math.floor(18.86 / 2.24) = 8
Số hàng = Math.floor(10.61 / 2.24) = 4
```

Kết quả: Sơ đồ 4 hàng × 8 cột = 32 ghế

## Lợi ích

1. **Linh hoạt**: Tự động thích ứng với phòng chiếu khác nhau
2. **Chính xác**: Hiển thị đúng trạng thái ghế thực tế
3. **Mở rộng**: Dễ dàng thêm loại phòng mới
4. **Tin cậy**: Xử lý lỗi tốt, không làm gián đoạn trải nghiệm người dùng
