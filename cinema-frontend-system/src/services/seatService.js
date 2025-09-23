import api from './api'

// Helper function để lấy token
function getAuthToken() {
  const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
  return userInfo.token
}

// Runtime discovery for seat API base path (avoids 404 due to different BE routes)
const SEAT_PATH_CACHE_KEY = 'SEAT_BASE_PATH_V1'
const SEAT_PATH_CANDIDATES = [
  '/api/ghe-ngoi',
  '/api/ghe_ngoi',
  '/api/ghengoi',
  '/api/seat',
  '/api/seats'
]

async function discoverSeatBasePath() {
  const cached = localStorage.getItem(SEAT_PATH_CACHE_KEY)
  if (cached) {
    return cached
  }
  const token = getAuthToken()
  for (const path of SEAT_PATH_CANDIDATES) {
    try {
      // Probe with a lightweight GET; many BE return pageable data
      const res = await api.get(path, {
        headers: { Authorization: token ? `Bearer ${token}` : undefined },
        params: { size: 1, page: 0 }
      })
      if (res && (res.status >= 200 && res.status < 300)) {
        localStorage.setItem(SEAT_PATH_CACHE_KEY, path)
        return path
      }
    } catch (_) { /* try next */ }
  }
  // Fallback to the first candidate
  return SEAT_PATH_CANDIDATES[0]
}

async function getSeatBasePath() {
  const path = await discoverSeatBasePath()
  return path
}

export async function fetchSeats(params = {}) {
  const token = getAuthToken()
  const basePath = await getSeatBasePath()
  console.log('🔄 Fetching seats with params:', params, 'basePath:', basePath)
  try {
    const response = await api.get(basePath, {
      headers: {
        'Authorization': token ? `Bearer ${token}` : undefined,
        'Content-Type': 'application/json'
      },
      params: {
        size: 20000,
        page: 0,
        ...params
      }
    })
    console.log('📊 fetchSeats response:', response.data)
    return response
  } catch (error) {
    // If 404, clear cache and retry once
    if (error?.response?.status === 404) {
      localStorage.removeItem(SEAT_PATH_CACHE_KEY)
      const retryPath = await getSeatBasePath()
      const response = await api.get(retryPath, {
        headers: {
          'Authorization': token ? `Bearer ${token}` : undefined,
          'Content-Type': 'application/json'
        },
        params: {
          size: 20000,
          page: 0,
          ...params
        }
      })
      return response
    }
    console.error('❌ fetchSeats error:', error)
    throw error
  }
}

// Function để load tất cả seats (nếu API có pagination)
export async function fetchAllSeats() {
  try {
    let allSeats = []
    let page = 0
    let hasMore = true
    const token = getAuthToken()
    const basePath = await getSeatBasePath()

    while (hasMore) {
      const response = await api.get(basePath, {
        headers: {
          'Authorization': token ? `Bearer ${token}` : undefined,
          'Content-Type': 'application/json'
        },
        params: {
          size: 2000,
          page: page
        }
      })

      console.log(`📄 Page ${page}: ${response.data.content?.length || 0} seats`)

      if (response.data.content && response.data.content.length > 0) {
        allSeats = allSeats.concat(response.data.content)
        page++
        hasMore = response.data.content.length === 2000 // Nếu trả về đủ 2000 items thì có thể còn trang tiếp theo
        console.log(`📊 Total so far: ${allSeats.length} seats`)
      } else {
        hasMore = false
        console.log('🛑 No more data')
      }
    }

    console.log(`✅ Loaded total ${allSeats.length} seats from ${page} pages`)
    return { data: { content: allSeats } }
  } catch (error) {
    console.error('❌ Error loading all seats:', error)
    throw error
  }
}

// Function để thử load tất cả seats mà không cần pagination
export async function fetchAllSeatsNoPagination() {
  try {
    const token = getAuthToken()
    const basePath = await getSeatBasePath()
    console.log('🔄 Trying to fetch all seats without pagination...')

    const response = await api.get(basePath, {
      headers: {
        'Authorization': token ? `Bearer ${token}` : undefined,
        'Content-Type': 'application/json'
      }
      // Không có params để lấy tất cả
    })

    console.log('📊 fetchAllSeatsNoPagination response:', response.data)

    if (Array.isArray(response.data)) {
      console.log(`✅ Loaded ${response.data.length} seats without pagination`)
      return { data: { content: response.data } }
    } else if (response.data && Array.isArray(response.data.content)) {
      console.log(`✅ Loaded ${response.data.content.length} seats from content array`)
      return response.data
    } else {
      console.log('⚠️ Unexpected response format:', response.data)
      return { data: { content: [] } }
    }
  } catch (error) {
    console.error('❌ Error in fetchAllSeatsNoPagination:', error)
    throw error
  }
}

export async function createSeat(data) {
  const token = getAuthToken()
  console.log('🚀 Creating seat with data:', data)
  console.log('🔑 Using token:', token ? 'Present' : 'Missing')

  const basePath = await getSeatBasePath()
  return api.post(basePath, data, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  })
}

// Function để tạo ghế tự động sử dụng endpoint chuyên dụng
export async function autoGenerateSeats(data) {
  const token = getAuthToken()
  console.log('🚀 Auto-generating seats with data:', data)
  console.log('🔑 Using token:', token ? 'Present' : 'Missing')

  const basePath = await getSeatBasePath()
  return api.post(`${basePath}/auto-generate-standard`, data, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  }).then(response => {
    console.log('✅ Auto-generate seats response:', response.data)
    return response
  }).catch(error => {
    console.error('❌ Auto-generate seats error:', error)
    throw error
  })
}

// Function để tạo ghế cho phòng nhỏ (không có ghế đôi)
export async function autoGenerateSeatsSmallRoom(data) {
  const token = getAuthToken()
  console.log('🚀 Auto-generating seats for small room with data:', data)
  console.log('🔑 Using token:', token ? 'Present' : 'Missing')

  const basePath = await getSeatBasePath()
  return api.post(`${basePath}/auto-generate`, data, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  }).then(response => {
    console.log('✅ Auto-generate small room seats response:', response.data)
    return response
  }).catch(error => {
    console.error('❌ Auto-generate small room seats error:', error)
    throw error
  })
}

export async function updateSeat(id, seatData) {
  const token = getAuthToken()
  const basePath = await getSeatBasePath()
  return api.put(`${basePath}/${id}`, seatData, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  })
}

// Cập nhật trạng thái ghế
export async function updateSeatStatus(id, status) {
  const token = getAuthToken()
  console.log('🔄 Updating seat status:', { id, status })
  const basePath = await getSeatBasePath()
  return api.put(`${basePath}/${id}/status`, { trangThai: status }, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  })
}

// Vô hiệu hóa ghế
export async function disableSeat(id) {
  const token = getAuthToken()
  console.log('🚫 Disabling seat:', id)
  console.log('🔑 Token available:', token ? 'Yes' : 'No')
  console.log('🔑 Token preview:', token ? token.substring(0, 20) + '...' : 'None')

  if (!token) {
    throw new Error('Không có token authentication! Vui lòng đăng nhập lại.')
  }

  const basePath = await getSeatBasePath()
  return api.put(`${basePath}/disable`, { idGheNgoi: id }, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  })
}

// Kích hoạt lại ghế
export async function enableSeat(id) {
  const token = getAuthToken()
  console.log('✅ Enabling seat:', id)
  console.log('🔑 Token available:', token ? 'Yes' : 'No')
  console.log('🔑 Token preview:', token ? token.substring(0, 20) + '...' : 'None')

  if (!token) {
    throw new Error('Không có token authentication! Vui lòng đăng nhập lại.')
  }

  const basePath = await getSeatBasePath()
  return api.put(`${basePath}/${id}/enable`, {}, {
    headers: {
      'Authorization': token ? `Bearer ${token}` : undefined,
      'Content-Type': 'application/json'
    }
  })
}

// Function để test seat endpoints
export async function testSeatEndpoints() {
  console.log('🧪 Testing Seat API endpoints...')
  const token = getAuthToken()

  if (!token) {
    console.error('❌ No authentication token found!')
    return
  }

  const discovered = await getSeatBasePath()
  console.log('🔎 Discovered seat base path:', discovered)

  // Test POST với dummy data
  const testSeatData = {
    hangGhe: 'A',
    soGhe: '01',
    idPhongChieu: 1,
    tenPhongChieu: 'Test Room',
    viTriGhe: 'Test-A01',
    trangThai: 'CON_TRONG',
    loaiGhe: 'Thuong'
  }
  try {
    console.log(`🔍 Testing POST ${discovered}...`)
    const response = await api.post(discovered, testSeatData, {
      headers: {
        'Authorization': token ? `Bearer ${token}` : undefined,
        'Content-Type': 'application/json'
      }
    })
    console.log(`✅ POST ${discovered} successful:`, response.status)
  } catch (error) {
    console.log(`❌ POST ${discovered} failed:`, error.response?.status, error.response?.data)
  }
}