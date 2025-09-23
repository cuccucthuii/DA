import axios from 'axios'
import { API_BASE_URL } from '../constants/api'

export function fetchBills() {
  return axios.get(`${API_BASE_URL}/api/bookings/history`)
}

// Lấy danh sách vé đã xóa (soft delete)
export async function fetchDeletedTickets() {
  const candidates = [
    `${API_BASE_URL}/api/bookings/deleted`,
    `${API_BASE_URL}/api/bill/deleted`,
    `${API_BASE_URL}/api/bookings?deleted=true`
  ]
  for (const url of candidates) {
    try {
      return await axios.get(url)
    } catch (_) { }
  }
  // cuối cùng ném lỗi
  return axios.get(`${API_BASE_URL}/api/bookings/deleted`)
}

// Soft delete một vé
export async function softDeleteTicket(ticketId) {
  const candidates = [
    { method: 'put', url: `${API_BASE_URL}/api/bookings/${ticketId}/soft-delete` },
    { method: 'delete', url: `${API_BASE_URL}/api/bookings/${ticketId}` },
    { method: 'put', url: `${API_BASE_URL}/api/bill/${ticketId}/soft-delete` }
  ]
  for (const c of candidates) {
    try {
      if (c.method === 'put') return await axios.put(c.url)
      if (c.method === 'delete') return await axios.delete(c.url)
    } catch (_) { }
  }
  return axios.put(`${API_BASE_URL}/api/bookings/${ticketId}/soft-delete`)
}

// Khôi phục vé đã xóa (soft delete)
export async function restoreTicket(ticketId) {
  const candidates = [
    `${API_BASE_URL}/api/bookings/${ticketId}/restore`,
    `${API_BASE_URL}/api/bill/${ticketId}/restore`
  ]
  for (const url of candidates) {
    try {
      return await axios.put(url)
    } catch (_) { }
  }
  return axios.put(`${API_BASE_URL}/api/bookings/${ticketId}/restore`)
}