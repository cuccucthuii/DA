import api from './api'

// Lấy thông tin phòng chiếu thực tế
export async function getRoomInfo(showTimeId) {
  try {
    const response = await api.get(`/api/rooms/showtime/${showTimeId}`)
    return response.data
  } catch (error) {
    console.error('Error fetching room info:', error)
    throw error
  }
}

// Tính toán sơ đồ ghế dựa trên diện tích phòng
export function calculateSeatLayout(roomInfo) {
  const { area, totalSeats, roomType } = roomInfo
  
  // Diện tích trung bình mỗi ghế
  const avgSeatArea = area / totalSeats
  
  // Tính số hàng và cột dựa trên tỷ lệ phòng (giả sử phòng có tỷ lệ 16:9)
  const aspectRatio = 16 / 9
  const roomWidth = Math.sqrt(area * aspectRatio)
  const roomHeight = area / roomWidth
  
  // Tính kích thước ghế (giả sử ghế vuông)
  const seatSize = Math.sqrt(avgSeatArea)
  
  // Tính số cột và hàng
  const cols = Math.floor(roomWidth / seatSize)
  const rows = Math.floor(roomHeight / seatSize)
  
  // Đảm bảo không vượt quá tổng số ghế
  const maxSeats = rows * cols
  const actualSeats = Math.min(totalSeats, maxSeats)
  
  // Tạo mảng hàng (A, B, C, ...)
  const seatRows = []
  for (let i = 0; i < rows; i++) {
    seatRows.push(String.fromCharCode(65 + i)) // A, B, C, ...
  }
  
  // Tạo mảng cột (1, 2, 3, ...)
  const seatCols = []
  for (let i = 1; i <= cols; i++) {
    seatCols.push(i)
  }
  
  return {
    rows: seatRows,
    columns: seatCols,
    totalSeats: actualSeats,
    roomInfo: {
      area,
      avgSeatArea,
      seatSize,
      roomWidth,
      roomHeight,
      aspectRatio
    }
  }
}

// Hiển thị sơ đồ ghế
export async function getSeatLayout(showTimeId) {
  try {
    const response = await api.get(`/api/seat-layout/showtime/${showTimeId}`)
    return response.data
  } catch (error) {
    console.error('Error fetching seat layout:', error)
    throw error
  }
}

// Tính giá tổng
export async function calculateTotal(seatData) {
  try {
    const response = await api.post('/api/seat-layout/calculate-total', seatData)
    return response.data
  } catch (error) {
    console.error('Error calculating total:', error)
    throw error
  }
}

// Giữ ghế
export async function holdSeats(seatSelectionData) {
  try {
    const response = await api.post('/api/seat-selection/hold', seatSelectionData)
    return response.data
  } catch (error) {
    console.error('Error holding seats:', error)
    throw error
  }
}

// Xác nhận đặt ghế
export async function confirmSeatSelection(confirmationData) {
  try {
    const response = await api.post('/api/seat-selection/confirm', confirmationData)
    return response.data
  } catch (error) {
    console.error('Error confirming seat selection:', error)
    throw error
  }
}

// Hủy giữ ghế (nếu cần)
export async function releaseSeats(seatSelectionData) {
  try {
    const response = await api.post('/api/seat-selection/release', seatSelectionData)
    return response.data
  } catch (error) {
    console.error('Error releasing seats:', error)
    throw error
  }
}

// Lấy thông tin ghế đã đặt
export async function getBookedSeats(showTimeId) {
  try {
    const response = await api.get(`/api/seat-layout/booked/${showTimeId}`)
    return response.data
  } catch (error) {
    console.error('Error fetching booked seats:', error)
    throw error
  }
}
