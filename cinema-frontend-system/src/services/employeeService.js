import api from './api'
import { USER_ENDPOINTS } from '@/constants/api'

// Lấy danh sách tất cả nhân viên (bao gồm quản lý)
export async function fetchEmployees() {
    console.log('🔄 fetchEmployees: Calling API...')

    // Lấy token từ userInfo (cách đúng như trong Login.vue)
    const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
    const token = userInfo.token

    console.log('🔑 Token for fetchEmployees:', token ? 'EXISTS' : 'MISSING')

    // Test nhiều endpoint để tìm endpoint đúng
    const endpoints = [
        '/api/employees',
        '/api/user/all',
        '/api/auth/employees',
        '/api/admin/employees'
    ]

    console.log('🔍 Testing multiple endpoints...')

    for (const endpoint of endpoints) {
        try {
            console.log(`🔄 Trying endpoint: ${endpoint}`)
            const response = await api.get(endpoint, {
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json'
                }
            })
            console.log(`✅ Success with endpoint: ${endpoint}`)
            console.log('📊 Response status:', response.status)
            console.log('📊 Response data:', response.data)
            console.log('📊 Response data type:', typeof response.data)
            console.log('📊 Response data is array:', Array.isArray(response.data))
            console.log('📊 Response data length:', response.data?.length || 'N/A')
            return response
        } catch (error) {
            console.log(`❌ Failed with endpoint: ${endpoint}`)
            console.log(`❌ Status: ${error.response?.status}`)
            console.log(`❌ Status Text: ${error.response?.statusText}`)
            console.log(`❌ Error message: ${error.message}`)
            if (error.response?.data) {
                console.log(`❌ Error data:`, error.response.data)
            }
            if (error.response?.headers) {
                console.log(`❌ Error headers:`, error.response.headers)
            }
        }
    }

    // Nếu tất cả endpoint đều fail, throw error
    throw new Error('Tất cả endpoint đều thất bại')
}

// Lấy thông tin nhân viên theo ID
export function getEmployeeById(id) {
    return api.get(`${USER_ENDPOINTS.GET_BY_ID}/${id}`)
}

// Tạo nhân viên mới
export function createEmployee(employeeData) {
    return api.post(USER_ENDPOINTS.ADD, employeeData)
}

// Cập nhật thông tin nhân viên
export function updateEmployee(id, employeeData) {
    return api.put(`${USER_ENDPOINTS.UPDATE}/${id}`, employeeData)
}

// Xóa nhân viên (soft delete)
export function deleteEmployee(id) {
    return api.delete(`${USER_ENDPOINTS.DELETE}/${id}`)
}

// Reset mật khẩu nhân viên
export function resetEmployeePassword(id, newPassword) {
    return api.put(`${USER_ENDPOINTS.UPDATE}/${id}/reset-password`, { password: newPassword })
}

// Thay đổi trạng thái nhân viên (active/inactive)
export function toggleEmployeeStatus(id) {
    return api.put(`${USER_ENDPOINTS.UPDATE}/${id}/toggle-status`)
}

// Lấy thống kê nhân viên
export function getEmployeeStats() {
    return api.get('/api/user/stats/employees')
}
