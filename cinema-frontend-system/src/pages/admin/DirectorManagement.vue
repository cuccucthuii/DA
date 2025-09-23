<template>
    <div class="director-management">
        <!-- Header -->
        <div class="page-header">
            <div class="header-content">
                <h1 class="page-title">
                    <span class="title-icon">🎬</span>
                    Quản lý đạo diễn
                </h1>
                <p class="page-subtitle">Quản lý thông tin đạo diễn trong hệ thống</p>
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">🎬</div>
                <div class="stat-content">
                    <div class="stat-number">{{ totalDirectors }}</div>
                    <div class="stat-label">Tổng đạo diễn</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">🏆</div>
                <div class="stat-content">
                    <div class="stat-number">{{ awardWinners }}</div>
                    <div class="stat-label">Giải thưởng</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">🎭</div>
                <div class="stat-content">
                    <div class="stat-number">{{ featuredDirectors }}</div>
                    <div class="stat-label">Đạo diễn nổi bật</div>
                </div>
            </div>
        </div>

        <!-- Table -->
        <div class="table-container">
            <table v-if="directors.length">
                <thead>
                    <tr>
                        <th>STT</th>
                        <th>Tên đạo diễn</th>
                        <th>Năm sinh</th>
                        <th>Quốc tịch</th>
                        <th>Giới tính</th>
                        <th>Tiểu sử</th>
                        <th>Chức năng</th>
                    </tr>
                </thead>
                <tbody>
                    <tr v-for="(d, idx) in paginatedDirectors" :key="d.idDaoDien || d.id_dao_dien || d.id">
                        <td>{{ (currentPage - 1) * pageSize + idx + 1 }}</td>
                        <td>{{ d.tenDaoDien || d.ten_dao_dien || d.ten || d.name || 'N/A' }}</td>
                        <td>{{ d.namSinh || d.nam_sinh || 'N/A' }}</td>
                        <td>{{ d.quocTich || d.quoc_tich || 'N/A' }}</td>
                        <td>{{ d.gioiTinh || d.gioi_tinh || 'N/A' }}</td>
                        <td>{{ d.tieuSu || d.tieu_su || 'N/A' }}</td>
                        <td>
                            <button class="btn-edit" @click="editDirector(d)">✏️</button>
                            <button class="btn-delete" @click="deleteDirector(d)">❌</button>
                        </td>
                    </tr>
                </tbody>
            </table>
            <p v-else class="empty">Không có dữ liệu đạo diễn.</p>
        </div>

        <!-- Pagination -->
        <div v-if="directors.length > 0" class="pagination">
            <button class="pagination-btn" :disabled="currentPage === 1" @click="goToPage(1)">
                ≪ Trang đầu
            </button>
            <button class="pagination-btn" :disabled="currentPage === 1" @click="goToPage(currentPage - 1)">
                ← Trang trước
            </button>

            <button v-for="page in visiblePages" :key="page" class="pagination-btn"
                :class="{ active: page === currentPage }" @click="goToPage(page)">
                {{ page }}
            </button>

            <button class="pagination-btn" :disabled="currentPage === totalPages" @click="goToPage(currentPage + 1)">
                Trang sau →
            </button>
            <button class="pagination-btn" :disabled="currentPage === totalPages" @click="goToPage(totalPages)">
                Trang cuối ≫
            </button>
        </div>
    </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { fetchDirectors } from '@/services/directorService'

const BASE_URL = 'http://localhost:8080'
const directors = ref([])
const showAddModal = ref(false)

// Pagination
const currentPage = ref(1)
const pageSize = ref(10)

// Computed properties for stats
const totalDirectors = computed(() => directors.value.length)
const activeDirectors = computed(() => directors.value.filter(d => d.trangThai === 'HOAT_DONG').length)
const awardWinners = computed(() => directors.value.filter(d => d.giaiThuong).length)
const featuredDirectors = computed(() => directors.value.filter(d => d.noiBat).length)

// Pagination computed properties
const totalPages = computed(() => Math.ceil(directors.value.length / pageSize.value))
const paginatedDirectors = computed(() => {
    const start = (currentPage.value - 1) * pageSize.value
    const end = start + pageSize.value
    return directors.value.slice(start, end)
})
const visiblePages = computed(() => {
    const pages = []
    const total = totalPages.value
    const current = currentPage.value

    // Hiển thị tối đa 5 trang
    let start = Math.max(1, current - 2)
    let end = Math.min(total, start + 4)

    // Điều chỉnh start nếu end gần cuối
    if (end - start < 4) {
        start = Math.max(1, end - 4)
    }

    for (let i = start; i <= end; i++) {
        pages.push(i)
    }
    return pages
})

function fullUrl(url) {
    if (!url) return '/dev.png'
    return url.startsWith('http') ? url : `${BASE_URL}${url}`
}

// Pagination functions
function goToPage(page) {
    if (page >= 1 && page <= totalPages.value) {
        currentPage.value = page
    }
}

function formatDate(d) {
    if (!d) return '-'
    try { return new Date(d).toISOString().slice(0, 10) } catch { return '-' }
}

function mapGender(g) {
    if (!g) return '-'
    const s = g.toString().toUpperCase()
    if (s === 'NAM') return 'Nam'
    if (s === 'NU') return 'Nữ'
    return 'Khác'
}

// Functions for table actions
function editDirector(director) {
    console.log('Edit director:', director)
    // TODO: Implement edit functionality
}

function deleteDirector(director) {
    console.log('Delete director:', director)
    // TODO: Implement delete functionality
}

// Function to add new director to the top of the list
function addNewDirector(newDirector) {
    // Thêm item mới lên đầu danh sách
    directors.value.unshift(newDirector)
    console.log('✅ New director added to top:', newDirector)
}

// Function to update director in place
function updateDirector(updatedDirector) {
    const index = directors.value.findIndex(d =>
        (d.idDaoDien || d.id_dao_dien) === (updatedDirector.idDaoDien || updatedDirector.id_dao_dien)
    )
    if (index !== -1) {
        directors.value[index] = updatedDirector
        console.log('✅ Director updated:', updatedDirector)
    }
}

// Function to remove director from list
function removeDirector(directorId) {
    directors.value = directors.value.filter(d =>
        (d.idDaoDien || d.id_dao_dien) !== directorId
    )
    console.log('✅ Director removed:', directorId)
}


onMounted(async () => {
    try {
        console.log('🔄 Loading directors...')
        const res = await fetchDirectors()
        console.log('📡 Directors API response:', res)
        console.log('📡 Response structure:', {
            data: res.data,
            status: res.status,
            statusText: res.statusText,
            headers: res.headers
        })

        // Thử nhiều cách lấy dữ liệu
        let directorsData = []
        if (res.data) {
            if (Array.isArray(res.data)) {
                directorsData = res.data
            } else if (res.data.data && Array.isArray(res.data.data)) {
                directorsData = res.data.data
            } else if (res.data.directors && Array.isArray(res.data.directors)) {
                directorsData = res.data.directors
            }
        }

        // Sắp xếp theo ID giảm dần để item mới nhất lên đầu
        directors.value = directorsData.sort((a, b) => (b.idDaoDien || b.id_dao_dien || 0) - (a.idDaoDien || a.id_dao_dien || 0))
        console.log('✅ Directors loaded:', directors.value.length, 'items')
        console.log('📋 Directors data (sorted by ID desc):', directors.value)

        // Kiểm tra nếu không có dữ liệu
        if (directors.value.length === 0) {
            console.log('⚠️ No directors data from API')
            console.log('🔍 API Response:', res)
            console.log('🔍 Response data:', res.data)
        }

        // Debug từng director
        directors.value.forEach((director, index) => {
            console.log(`Director ${index + 1}:`, {
                // camelCase (backend trả về)
                idDaoDien: director.idDaoDien,
                tenDaoDien: director.tenDaoDien,
                namSinh: director.namSinh,
                quocTich: director.quocTich,
                gioiTinh: director.gioiTinh,
                tieuSu: director.tieuSu,
                // snake_case (fallback)
                id_dao_dien: director.id_dao_dien,
                ten_dao_dien: director.ten_dao_dien,
                nam_sinh: director.nam_sinh,
                quoc_tich: director.quoc_tich,
                gioi_tinh: director.gioi_tinh,
                tieu_su: director.tieu_su,
                fullObject: director
            })
        })
    } catch (e) {
        console.error('❌ Error loading directors:', e)
        console.error('❌ Error details:', {
            message: e.message,
            status: e.response?.status,
            statusText: e.response?.statusText,
            data: e.response?.data
        })

        // Kiểm tra loại lỗi
        if (e.response?.status === 403) {
            console.error('🚫 403 Forbidden - Có thể do:')
            console.error('   - Chưa đăng nhập')
            console.error('   - Token hết hạn')
            console.error('   - Không có quyền truy cập')
        } else if (e.response?.status === 401) {
            console.error('🔐 401 Unauthorized - Token không hợp lệ')
        } else if (e.response?.status === 500) {
            console.error('💥 500 Internal Server Error - Lỗi backend:')
            console.error('   - AttributeConverter error')
            console.error('   - Database mapping issue')
            console.error('   - Enum conversion problem')
            console.error('   - Cần sửa backend trước')
        } else if (e.code === 'ECONNREFUSED') {
            console.error('🔌 Connection refused - Backend có thể chưa chạy')
        }

        directors.value = []
    }
})
</script>

<style scoped>
.director-management {
    padding: 24px;
    background: #f8f9fa;
    min-height: 100vh;
}

/* Header */
.page-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 32px;
    background: #fff;
    padding: 24px;
    border-radius: 16px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.header-content {
    flex: 1;
}

.page-title {
    display: flex;
    align-items: center;
    gap: 12px;
    margin: 0;
    font-size: 28px;
    font-weight: 700;
    color: #000 !important;
}

.title-icon {
    font-size: 32px;
}

.page-subtitle {
    margin: 8px 0 0;
    color: #000 !important;
    font-size: 16px;
    opacity: 0.8;
}

.header-actions {
    display: flex;
    gap: 12px;
}

.btn {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 12px 24px;
    border: none;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 500;
    cursor: pointer;
    transition: all 0.2s;
    text-decoration: none;
}

.btn-primary {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: #000 !important;
}

.btn-primary:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(102, 126, 234, 0.3);
}

.btn-icon {
    font-size: 16px;
}

/* Stats Grid */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 24px;
    margin-bottom: 32px;
}

.stat-card {
    background: #fff;
    padding: 24px;
    border-radius: 16px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
    display: flex;
    align-items: center;
    gap: 16px;
    transition: transform 0.2s;
}

.stat-card:hover {
    transform: translateY(-4px);
}

.stat-icon {
    font-size: 32px;
    width: 60px;
    height: 60px;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 12px;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.stat-content {
    flex: 1;
}

.stat-number {
    font-size: 32px;
    font-weight: 700;
    color: #000 !important;
    line-height: 1;
    margin-bottom: 4px;
}

.stat-label {
    font-size: 14px;
    color: #000 !important;
    opacity: 0.8;
    font-weight: 500;
}


.table-container {
    background: #fff;
    border-radius: 12px;
    padding: 16px;
}

table {
    width: 100%;
    border-collapse: collapse;
}

th,
td {
    padding: 10px 12px;
    border-bottom: 1px solid #f1f2f6;
    text-align: left;
    color: #000 !important;
}

th {
    background-color: #f8f9fa;
    font-weight: 600;
    color: #000 !important;
}

.avatar {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    object-fit: cover;
    border: 1px solid #e2e8f0;
}

.empty {
    padding: 16px;
    color: #95a5a6;
}

.btn-edit,
.btn-delete {
    background: none;
    border: none;
    padding: 6px 8px;
    margin: 0 2px;
    border-radius: 4px;
    cursor: pointer;
    font-size: 14px;
    transition: background-color 0.2s;
}

.btn-edit {
    color: #f39c12;
}

.btn-edit:hover {
    background-color: #fef5e7;
}

.btn-delete {
    color: #e74c3c;
}

.btn-delete:hover {
    background-color: #fdf2f2;
}

/* Pagination */
.pagination {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 8px;
    margin-top: 24px;
    padding: 16px 0;
}

.pagination-btn {
    padding: 8px 12px;
    border: 1px solid #e2e8f0;
    background: white;
    color: #374151;
    border-radius: 6px;
    cursor: pointer;
    font-size: 14px;
    font-weight: 500;
    transition: all 0.2s;
    min-width: 40px;
    text-align: center;
}

.pagination-btn:hover:not(:disabled) {
    background: #f8f9fa;
    border-color: #d1d5db;
}

.pagination-btn:disabled {
    opacity: 0.5;
    cursor: not-allowed;
    background: #f9fafb;
}

.pagination-btn.active {
    background: #8b5cf6;
    color: white;
    border-color: #8b5cf6;
}

.pagination-btn.active:hover {
    background: #7c3aed;
    border-color: #7c3aed;
}

.biography {
    max-width: 200px;
    word-wrap: break-word;
    line-height: 1.4;
}
</style>
