import api from './api'

// Fetch directors from database
export async function fetchDirectors(params = {}) {
    try {
        console.log('🔄 Fetching directors from /api/dao-dien...')
        const response = await api.get('/api/dao-dien', { params })
        console.log('✅ Directors API response:', response)
        return response
    } catch (e) {
        console.error('❌ Error fetching directors:', e)
        console.log('🔄 Returning empty directors array')
        // Return empty data instead of throwing error
        return { data: [] }
    }
}


