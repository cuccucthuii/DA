import api from './api'
import { USER_ENDPOINTS } from '@/constants/api'

// Lấy danh sách tất cả khách hàng
export function fetchCustomers() {
    // Sử dụng endpoint mới cho khách hàng với size lớn để lấy tất cả
    return api.get('/api/customers?page=0&size=1000')
}

// Lấy thông tin khách hàng theo ID
export function getCustomerById(id) {
    return api.get(`${USER_ENDPOINTS.GET_BY_ID}/${id}`)
}

// Tạo khách hàng mới
export function createCustomer(customerData) {
    return api.post(USER_ENDPOINTS.ADD, customerData)
}

// Cập nhật thông tin khách hàng
export function updateCustomer(id, customerData) {
    return api.put(`${USER_ENDPOINTS.UPDATE}/${id}`, customerData)
}

// Xóa khách hàng (soft delete)
export function deleteCustomer(id) {
    return api.delete(`${USER_ENDPOINTS.DELETE}/${id}`)
}

// Lấy lịch sử mua vé của khách hàng
export function getCustomerTicketHistory(customerId) {
    return api.get(`/api/users/${customerId}/tickets`)
}

// Lấy thống kê chi tiêu của khách hàng
export function getCustomerSpendingStats(customerId) {
    return api.get(`/api/users/${customerId}/spending-stats`)
}

// Lấy thống kê khách hàng tổng quan
export function getCustomerStats() {
    return api.get('/api/users/stats/customers')
}

// Tìm kiếm khách hàng theo tên, email, số điện thoại
export function searchCustomers(query) {
    return api.get(`/api/users/search/customers?q=${encodeURIComponent(query)}`)
}

// Lấy danh sách khách hàng VIP (chi tiêu cao)
export function getVipCustomers() {
    return api.get('/api/users/vip-customers')
}
