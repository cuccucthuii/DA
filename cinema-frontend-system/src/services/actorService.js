import api from './api'

// Fetch actors from database
export async function fetchActors(params = {}) {
    try {
        console.log('🔄 Fetching actors from /api/dien-vien...')
        const response = await api.get('/api/dien-vien', { params })
        console.log('✅ Actors API response:', response)
        return response
    } catch (e) {
        console.error('❌ Error fetching actors:', e)
        console.log('🔄 Returning empty actors array')
        // Return empty data instead of throwing error
        return { data: [] }
    }
}
