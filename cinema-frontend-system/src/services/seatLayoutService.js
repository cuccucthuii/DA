import api from './api'

// Lấy thông tin phòng chiếu thực tế
export async function getRoomInfo(showTimeId) {
  try {
    const response = await api.get(`/api/phong_chieu/${showTimeId}`)
    return response.data
  } catch (error) {
    console.error('Error fetching room info:', error)
    throw error
  }
}

export function calculateSeatLayout(seatData) {
  if (!seatData || !Array.isArray(seatData)) {
    console.warn('Invalid seat data provided to calculateSeatLayout')
    return {
      rows: [],
      columns: [],
      totalSeats: 0,
      seatMap: new Map()
    }
  }

  // Extract unique rows and columns from the API data
  const uniqueRows = [...new Set(seatData.map(seat => seat.hangGhe))].sort()
  const uniqueCols = [...new Set(seatData.map(seat => parseInt(seat.soGhe)))].sort((a, b) => a - b)
  
  // Create a Map for quick seat lookup by position
  const seatMap = new Map()
  seatData.forEach(seat => {
    const key = `${seat.hangGhe}${seat.soGhe}`
    seatMap.set(key, {
      id: seat.idGheNgoi,
      position: seat.viTriGhe,
      price: seat.giaGhe,
      status: seat.trangThai,
      type: seat.loaiGhe,
      roomId: seat.idPhongChieu,
      roomName: seat.tenPhongChieu
    })
  })

  // Get room info from the first seat (all seats belong to same room)
  const firstSeat = seatData[0]
  const roomInfo = {
    id: firstSeat.idPhongChieu,
    name: firstSeat.tenPhongChieu,
    totalSeats: seatData.length,
    availableSeats: seatData.filter(seat => seat.trangThai === 'CON_TRONG').length,
    bookedSeats: seatData.filter(seat => seat.trangThai === 'DA_DAT').length
  }

  // Calculate seat type distribution
  const seatTypes = seatData.reduce((acc, seat) => {
    const type = seat.loaiGhe
    if (!acc[type]) {
      acc[type] = { count: 0, price: seat.giaGhe }
    }
    acc[type].count++
    return acc
  }, {})

  return {
    rows: uniqueRows,
    columns: uniqueCols,
    totalSeats: seatData.length,
    seatMap: seatMap,
    roomInfo: roomInfo,
    seatTypes: seatTypes,
    // Helper function to get seat info by position
    getSeat: (row, col) => seatMap.get(`${row}${col}`),
    // Helper function to check if seat is available
    isSeatAvailable: (row, col) => {
      const seat = seatMap.get(`${row}${col}`)
      return seat && seat.status === 'CON_TRONG'
    },
    // Helper function to get seat price by position
    getSeatPrice: (row, col) => {
      const seat = seatMap.get(`${row}${col}`)
      return seat ? seat.price : 0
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
