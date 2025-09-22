# Cập nhật Flow Booking - Bỏ bước chọn suất chiếu

## Tóm tắt thay đổi

Đã cập nhật flow booking để bỏ bước "Chọn suất chiếu" ở trang booking và chuyển thẳng từ trang showtimes đến trang chọn ghế.

## Các thay đổi chính

### 1. **Trang Booking (`src/views/customer/BookingPage.vue`)**

#### ✅ Bỏ bước chọn suất chiếu
- **Trước**: Step 1 có 4 trường: Phim, Rạp, Ngày, Suất chiếu
- **Sau**: Step 1 chỉ có 3 trường: Phim, Rạp, Ngày + nút "Xem lịch chiếu"

#### ✅ Thêm nút "Xem lịch chiếu"
```vue
<button
  type="button"
  class="btn-showtime-selector"
  @click="goToShowtimesPage"
  :disabled="!canGoToShowtimes"
>
  📅 Xem lịch chiếu và chọn suất
</button>
```

#### ✅ Logic mới
- **`canGoToShowtimes`**: Kiểm tra đã chọn đủ phim, rạp, ngày
- **`goToShowtimesPage()`**: Chuyển đến trang showtimes với query parameters
- **Xử lý step từ URL**: Tự động chuyển đến step 2 khi có `step=2` trong URL

#### ✅ CSS cho nút mới
```css
.btn-showtime-selector {
  background: linear-gradient(90deg, #feca57 0%, #ff9ff3 100%);
  color: #18191a;
  box-shadow: 0 2px 8px #feca5722;
  width: 100%;
  margin-right: 0;
  text-transform: none;
  letter-spacing: 0.5px;
}
```

### 2. **Trang Showtimes (`src/pages/USER/ShowtimesPage.vue`)**

#### ✅ Cập nhật redirect
- **Trước**: Chuyển đến trang booking step 1
- **Sau**: Chuyển thẳng đến trang booking step 2 (chọn ghế)

```javascript
function onShowtimeSelected(showtimeData) {
  router.push({ 
    path: '/booking', 
    query: { 
      movieId: String(showtimeData.movie.idPhim || showtimeData.movie.id),
      cinemaId: String(showtimeData.cinema.idRapChieu || showtimeData.cinema.id),
      date: showtimeData.date,
      time: showtimeData.time,
      scheduleId: String(showtimeData.scheduleId),
      step: '2' // Chuyển thẳng đến step 2 (chọn ghế)
    }
  })
}
```

#### ✅ Xử lý query parameters
- Tự động chọn phim, rạp, ngày từ query parameters khi vào trang showtimes
- Tích hợp với flow từ trang booking

## Flow mới

### **Trước đây:**
1. **Trang Booking** → Chọn phim, rạp, ngày, suất chiếu
2. **Trang Booking** → Chọn ghế  
3. **Trang Booking** → Thông tin khách hàng

### **Bây giờ:**
1. **Trang Booking** → Chọn phim, rạp, ngày → Nhấn "Xem lịch chiếu"
2. **Trang Showtimes** → Chọn suất chiếu → **Chuyển thẳng đến chọn ghế**
3. **Trang Booking** → Chọn ghế
4. **Trang Booking** → Thông tin khách hàng

## Lợi ích

### ✅ **UX tốt hơn**
- Giảm số bước trong trang booking
- Tập trung vào việc chọn suất chiếu ở trang chuyên dụng
- Flow tự nhiên hơn

### ✅ **Tính nhất quán**
- Trang showtimes là nơi chính để xem và chọn suất chiếu
- Trang booking tập trung vào việc chọn ghế và thanh toán

### ✅ **Linh hoạt**
- Có thể vào showtimes từ nhiều nơi khác nhau
- Dễ dàng thêm tính năng lọc, tìm kiếm suất chiếu

## Cách sử dụng

### **Từ trang booking:**
1. Chọn phim, rạp, ngày
2. Nhấn "📅 Xem lịch chiếu và chọn suất"
3. Chọn suất chiếu ở trang showtimes
4. Tự động chuyển đến chọn ghế

### **Từ trang showtimes:**
1. Chọn phim, rạp, ngày (hoặc từ query parameters)
2. Chọn suất chiếu
3. Tự động chuyển đến chọn ghế

## Technical Details

### **Query Parameters**
- `movieId`: ID phim
- `cinemaId`: ID rạp chiếu  
- `date`: Ngày chiếu
- `time`: Giờ chiếu
- `scheduleId`: ID lịch chiếu
- `step`: Bước hiện tại (1, 2, 3)

### **State Management**
- Form state được đồng bộ qua URL parameters
- Tự động khôi phục trạng thái khi refresh trang
- Xử lý edge cases (thiếu data, invalid parameters)

## Testing

### **Test Cases**
1. ✅ Chọn phim, rạp, ngày → Nhấn "Xem lịch chiếu" → Chọn suất → Chuyển đến chọn ghế
2. ✅ Vào showtimes với query parameters → Chọn suất → Chuyển đến chọn ghế  
3. ✅ Refresh trang ở step 2 → Giữ nguyên trạng thái
4. ✅ Validation: Không cho phép chuyển nếu thiếu thông tin

### **Edge Cases**
- ✅ Thiếu movieId, cinemaId, date
- ✅ Invalid step parameter
- ✅ Network errors khi load data
- ✅ Back/Forward browser navigation

## Kết luận

Flow booking đã được cải tiến để:
- **Đơn giản hóa** trang booking
- **Tối ưu hóa** trải nghiệm người dùng
- **Tăng tính nhất quán** trong ứng dụng
- **Dễ dàng maintain** và mở rộng

Người dùng giờ đây có trải nghiệm mượt mà hơn khi đặt vé, với ít bước hơn và flow logic hơn.
