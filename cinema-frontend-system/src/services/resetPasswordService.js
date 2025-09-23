import api from './api'
import { USER_ENDPOINTS } from '@/constants/api'

// Reset mật khẩu nhân viên theo id
export function resetEmployeePassword(id, newPassword) {
    // Prefer dedicated endpoint; fallback to generic update path
    const candidates = [
        `${USER_ENDPOINTS.UPDATE}/${id}/reset-password`,
        `/api/employees/${id}/reset-password`,
        `${USER_ENDPOINTS.UPDATE}/${id}`
    ]

    // Try the first two reset endpoints; if both fail and we have to fallback, send body with password
    return api.put(candidates[0], { password: newPassword }).catch(() =>
        api.put(candidates[1], { password: newPassword }).catch(() =>
            api.put(candidates[2], { password: newPassword })
        )
    )
}

// Helper to test which endpoint works in current backend
export async function testResetPasswordEndpoints(id = 0) {
    const endpoints = [
        `${USER_ENDPOINTS.UPDATE}/${id}/reset-password`,
        `/api/employees/${id}/reset-password`,
        `${USER_ENDPOINTS.UPDATE}/${id}`
    ]
    const results = []
    for (const ep of endpoints) {
        try {
            await api.options(ep)
            results.push({ endpoint: ep, ok: true })
        } catch (e) {
            results.push({ endpoint: ep, ok: false, status: e?.response?.status })
        }
    }
    return results
}


