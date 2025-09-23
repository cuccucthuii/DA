import api from './api'

export function fetchRooms() {
  console.log('🔄 Gọi API fetchRooms...')
  return api.get('/api/phong_chieu')
    .then(response => {
      console.log('✅ fetchRooms response:', response)
      return response
    })
    .catch(error => {
      console.error('❌ fetchRooms error:', error)
      throw error
    })
}

export function fetchTrashRooms() {
  console.log('🗑️ Calling fetchTrashRooms API...')
  return api.get('/api/phong_chieu/trash')
    .then(response => {
      console.log('✅ fetchTrashRooms response:', response)
      return response
    })
    .catch(error => {
      console.error('❌ fetchTrashRooms error:', error)
      throw error
    })
}

export function deleteRoom(id) {
  return api.delete(`/api/phong_chieu/${id}`)
}

export function softDeleteRoom(id) {
  console.log('🗑️ Calling softDeleteRoom API for ID:', id)

  // Lấy token từ userInfo (cách đúng như trong Login.vue)
  const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
  const token = userInfo.token

  console.log('🔑 Token for softDelete:', token ? 'EXISTS' : 'MISSING')

  return api.put(`/api/phong_chieu/${id}/soft-delete`, {}, {
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    }
  })
    .then(response => {
      console.log('✅ softDeleteRoom response:', response)
      console.log('📊 Response status:', response.status)
      console.log('📊 Response data:', response.data)
      return response
    })
    .catch(error => {
      console.error('❌ softDeleteRoom error:', error)
      console.error('❌ Error response:', error.response?.data)
      console.error('❌ Error status:', error.response?.status)
      throw error
    })
}

export function restoreRoom(id) {
  console.log('♻️ Calling restoreRoom API for ID:', id)

  // Lấy token từ userInfo (cách đúng như trong Login.vue)
  const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
  const token = userInfo.token

  console.log('🔑 Token for restore:', token ? 'EXISTS' : 'MISSING')

  return api.put(`/api/phong_chieu/${id}/restore`, {}, {
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    }
  })
    .then(response => {
      console.log('✅ restoreRoom response:', response)
      console.log('📊 Response status:', response.status)
      console.log('📊 Response data:', response.data)
      return response
    })
    .catch(error => {
      console.error('❌ restoreRoom error:', error)
      console.error('❌ Error response:', error.response?.data)
      console.error('❌ Error status:', error.response?.status)
      throw error
    })
}

export function permanentlyDeleteRoom(id) {
  console.log('🗑️ Calling permanentlyDeleteRoom API for ID:', id)
  return api.delete(`/api/phong_chieu/${id}/permanent`)
    .then(response => {
      console.log('✅ permanentlyDeleteRoom response:', response)
      return response
    })
    .catch(error => {
      console.error('❌ permanentlyDeleteRoom error:', error)
      throw error
    })
}

export function createRoom(data) {
  console.log('🚀 Gọi API createRoom với data:', data)
  console.log('📡 URL:', '/api/phong_chieu')
  return api.post('/api/phong_chieu', data)
    .then(response => {
      console.log('✅ createRoom response:', response)
      return response
    })
    .catch(error => {
      console.error('❌ createRoom error:', error)
      console.error('❌ Error response:', error.response?.data)
      throw error
    })
}

export function updateRoom(id, data) {
  return api.put(`/api/phong_chieu/${id}`, data)
}