<template>
    <div class="actor-management">
        <!-- Header -->
        <div class="page-header">
            <div class="header-content">
                <h1 class="page-title">
                    <span class="title-icon">🎭</span>
                    Quản lý diễn viên
                </h1>
                <p class="page-subtitle">Quản lý thông tin diễn viên trong hệ thống</p>
            </div>
            <div class="header-actions">
                <button class="btn btn-primary" @click="showAddModal = true">
                    <span class="btn-icon">➕</span>
                    <span class="btn-text">Thêm diễn viên</span>
                </button>
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">👥</div>
                <div class="stat-content">
                    <div class="stat-number">{{ totalActors }}</div>
                    <div class="stat-label">Tổng diễn viên</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">⭐</div>
                <div class="stat-content">
                    <div class="stat-number">{{ activeActors }}</div>
                    <div class="stat-label">Đang hoạt động</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">🎬</div>
                <div class="stat-content">
                    <div class="stat-number">{{ featuredActors }}</div>
                    <div class="stat-label">Diễn viên nổi bật</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">🏆</div>
                <div class="stat-content">
                    <div class="stat-number">{{ awardWinners }}</div>
                    <div class="stat-label">Giải thưởng</div>
                </div>
            </div>
        </div>

        <!-- Filters -->
        <div class="filters-section">
            <div class="filter-group">
                <label class="filter-label">
                    <span class="filter-icon">🔍</span>
                    Tìm kiếm diễn viên
                </label>
                <div class="input-wrapper">
                    <input v-model="searchQuery" class="filter-input" placeholder="Nhập tên, quốc tịch..." />
                    <span class="input-icon">🔍</span>
                </div>
            </div>
            <div class="filter-group">
                <label class="filter-label">
                    <span class="filter-icon">🌍</span>
                    Quốc tịch
                </label>
                <select v-model="nationalityFilter" class="filter-select">
                    <option value="">Tất cả quốc tịch</option>
                    <option value="Vietnam">Việt Nam</option>
                    <option value="Korea">Hàn Quốc</option>
                    <option value="China">Trung Quốc</option>
                    <option value="USA">Mỹ</option>
                    <option value="Japan">Nhật Bản</option>
                </select>
            </div>
            <div class="filter-group">
                <label class="filter-label">
                    <span class="filter-icon">⭐</span>
                    Trạng thái
                </label>
                <select v-model="statusFilter" class="filter-select">
                    <option value="">Tất cả trạng thái</option>
                    <option value="ACTIVE">Hoạt động</option>
                    <option value="INACTIVE">Không hoạt động</option>
                </select>
            </div>
            <div class="filter-actions">
                <button class="btn btn-clear-filters" @click="clearFilters" v-if="hasActiveFilters">
                    <span class="btn-icon">🔄</span>
                    <span class="btn-text">Xóa bộ lọc</span>
                </button>
            </div>
        </div>

        <!-- Table -->
        <div class="table-container">
            <table class="actors-table">
                <thead>
                    <tr>
                        <th>STT</th>
                        <th>Tên diễn viên</th>
                        <th>Chức năng</th>
                    </tr>
                </thead>
                <tbody>
                    <tr v-for="(actor, index) in paginatedActors" :key="actor.id_dien_vien || actor.id">
                        <td>{{ (currentPage - 1) * pageSize + index + 1 }}</td>
                        <td>
                            <div class="actor-info">
                                <div class="actor-name">{{ actor.ten_dien_vien || actor.tenDienVien || 'N/A' }}</div>
                            </div>
                        </td>
                        <td class="actions-cell">
                            <button class="edit action-btn" @click="editActor(actor)" title="Chỉnh sửa">✏️</button>
                            <button class="delete action-btn" @click="deleteActor(actor)" title="Xóa">🗑️</button>
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>

        <!-- Pagination -->
        <div v-if="filteredActors.length > 0" class="pagination">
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

        <!-- Add Actor Modal -->
        <div v-if="showAddModal" class="modal-overlay" @click.self="closeAddModal">
            <div class="modal-content">
                <div class="modal-header">
                    <h3>Thêm diễn viên mới</h3>
                    <button class="close-btn" @click="closeAddModal">✕</button>
                </div>
                <div class="modal-body">
                    <form @submit.prevent="submitAddActor">
                        <div class="form-section">
                            <h4 class="section-title">Thông tin cơ bản</h4>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Tên diễn viên *</label>
                                    <input v-model="newActor.tenDienVien" type="text" required
                                        placeholder="Nhập tên diễn viên" />
                                </div>
                                <div class="form-group">
                                    <label>Năm sinh *</label>
                                    <input v-model="newActor.namSinh" type="number" required placeholder="1990"
                                        min="1900" max="2024" />
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Quốc tịch *</label>
                                    <select v-model="newActor.quocTich" required>
                                        <option value="">Chọn quốc tịch</option>
                                        <option value="Vietnam">Việt Nam</option>
                                        <option value="Korea">Hàn Quốc</option>
                                        <option value="China">Trung Quốc</option>
                                        <option value="USA">Mỹ</option>
                                        <option value="Japan">Nhật Bản</option>
                                    </select>
                                </div>
                                <div class="form-group">
                                    <label>Giới tính *</label>
                                    <select v-model="newActor.gioiTinh" required>
                                        <option value="">Chọn giới tính</option>
                                        <option value="NAM">Nam</option>
                                        <option value="NU">Nữ</option>
                                        <option value="KHAC">Khác</option>
                                    </select>
                                </div>
                            </div>
                            <div class="form-group">
                                <label>Tiểu sử</label>
                                <textarea v-model="newActor.tieuSu" placeholder="Nhập tiểu sử diễn viên..."
                                    rows="3"></textarea>
                            </div>
                            <div class="form-group">
                                <label>Ảnh đại diện</label>
                                <input type="file" @change="handleImageUpload" accept="image/*" />
                            </div>
                        </div>

                        <div class="info-box">
                            <div class="info-icon">ℹ️</div>
                            <div class="info-text">
                                <strong>Lưu ý:</strong> Các trường có dấu * là bắt buộc.
                                Ảnh đại diện sẽ được tải lên và hiển thị trong danh sách diễn viên.
                            </div>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button class="btn btn-secondary" @click="closeAddModal">Hủy</button>
                    <button class="btn btn-primary" @click="submitAddActor" :disabled="isSubmitting">
                        <span v-if="isSubmitting" class="loading-spinner"></span>
                        {{ isSubmitting ? 'Đang thêm...' : 'Thêm diễn viên' }}
                    </button>
                </div>
            </div>
        </div>
    </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { fetchActors } from '@/services/actorService'

// Reactive data
const actors = ref([])
const searchQuery = ref('')
const nationalityFilter = ref('')
const statusFilter = ref('')
const currentPage = ref(1)
const pageSize = ref(10)
const showAddModal = ref(false)
const isSubmitting = ref(false)

// New actor form
const newActor = ref({
    tenDienVien: '',
    namSinh: '',
    quocTich: '',
    gioiTinh: '',
    tieuSu: '',
    anhDaiDien: null
})

// Computed properties
const filteredActors = computed(() => {
    let filtered = actors.value

    if (searchQuery.value) {
        const q = searchQuery.value.toLowerCase()
        filtered = filtered.filter(actor =>
            (actor.tenDienVien || '').toLowerCase().includes(q) ||
            (actor.quocTich || '').toLowerCase().includes(q)
        )
    }

    if (nationalityFilter.value) {
        filtered = filtered.filter(actor => actor.quocTich === nationalityFilter.value)
    }

    if (statusFilter.value) {
        filtered = filtered.filter(actor => actor.trangThai === statusFilter.value)
    }

    return filtered
})

const paginatedActors = computed(() => {
    const start = (currentPage.value - 1) * pageSize.value
    const end = start + pageSize.value
    return filteredActors.value.slice(start, end)
})

const totalPages = computed(() => Math.ceil(filteredActors.value.length / pageSize.value))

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

const totalActors = computed(() => actors.value.length)
const activeActors = computed(() => actors.value.filter(actor => actor.trangThai === 'ACTIVE').length)
const featuredActors = computed(() => actors.value.filter(actor => actor.noiBat).length)
const awardWinners = computed(() => actors.value.filter(actor => actor.giaiThuong).length)

const hasActiveFilters = computed(() =>
    searchQuery.value || nationalityFilter.value || statusFilter.value
)

// Methods
function formatGender(gender) {
    if (!gender) return 'N/A'
    const genderMap = {
        'NAM': 'Nam',
        'NU': 'Nữ',
        'KHAC': 'Khác'
    }
    return genderMap[gender] || gender
}

function formatStatus(status) {
    if (!status) return 'N/A'
    return status === 'ACTIVE' ? 'Hoạt động' : 'Không hoạt động'
}

function getStatusClass(status) {
    if (!status) return 'status-default'
    return status === 'ACTIVE' ? 'status-active' : 'status-inactive'
}

function clearFilters() {
    searchQuery.value = ''
    nationalityFilter.value = ''
    statusFilter.value = ''
    currentPage.value = 1
}

// Pagination functions
function goToPage(page) {
    if (page >= 1 && page <= totalPages.value) {
        currentPage.value = page
    }
}

// Functions to manage actors list
function addNewActor(newActor) {
    // Thêm item mới lên đầu danh sách
    actors.value.unshift(newActor)
    console.log('✅ New actor added to top:', newActor)
}

function updateActor(updatedActor) {
    const index = actors.value.findIndex(a =>
        (a.id_dien_vien || a.idDienVien) === (updatedActor.id_dien_vien || updatedActor.idDienVien)
    )
    if (index !== -1) {
        actors.value[index] = updatedActor
        console.log('✅ Actor updated:', updatedActor)
    }
}

function removeActor(actorId) {
    actors.value = actors.value.filter(a =>
        (a.id_dien_vien || a.idDienVien) !== actorId
    )
    console.log('✅ Actor removed:', actorId)
}

function viewActor(actor) {
    console.log('Xem diễn viên:', actor)
    // TODO: Implement view actor details
}

function editActor(actor) {
    console.log('Chỉnh sửa diễn viên:', actor)
    // TODO: Implement edit actor
}

function deleteActor(actor) {
    console.log('Xóa diễn viên:', actor)
    // TODO: Implement delete actor
}

function closeAddModal() {
    showAddModal.value = false
    resetForm()
}

function resetForm() {
    newActor.value = {
        tenDienVien: '',
        namSinh: '',
        quocTich: '',
        gioiTinh: '',
        tieuSu: '',
        anhDaiDien: null
    }
}

function handleImageUpload(event) {
    const file = event.target.files[0]
    if (file) {
        newActor.value.anhDaiDien = file
    }
}

async function submitAddActor() {
    if (!newActor.value.tenDienVien || !newActor.value.namSinh ||
        !newActor.value.quocTich || !newActor.value.gioiTinh) {
        alert('❌ Vui lòng điền đầy đủ thông tin bắt buộc!')
        return
    }

    isSubmitting.value = true

    try {
        // TODO: Implement API call to add actor
        await new Promise(resolve => setTimeout(resolve, 2000)) // Mock delay

        // Tạo actor mới với ID giả (sẽ được thay thế bằng ID thật từ API)
        const newActorData = {
            id_dien_vien: Date.now(), // ID tạm thời
            ten_dien_vien: newActor.value.tenDienVien,
            nam_sinh: newActor.value.namSinh,
            quoc_tich: newActor.value.quocTich,
            gioi_tinh: newActor.value.gioiTinh,
            tieu_su: newActor.value.tieuSu || null,
            anh_dai_dien: newActor.value.anhDaiDien || '/images/actors/default.png'
        }

        // Thêm lên đầu danh sách thay vì reload
        addNewActor(newActorData)

        alert('✅ Thêm diễn viên thành công!')
        closeAddModal()

        // Reset form
        newActor.value = {
            tenDienVien: '',
            namSinh: '',
            quocTich: '',
            gioiTinh: '',
            tieuSu: '',
            anhDaiDien: ''
        }
    } catch (error) {
        console.error('❌ Lỗi khi thêm diễn viên:', error)
        alert('❌ Có lỗi xảy ra khi thêm diễn viên!')
    } finally {
        isSubmitting.value = false
    }
}

async function loadActors() {
    try {
        console.log('🔄 Loading actors...')
        const res = await fetchActors()
        console.log('📡 Actors API response:', res)

        // Sắp xếp theo ID giảm dần để item mới nhất lên đầu
        const actorsData = res.data || []
        actors.value = actorsData.sort((a, b) => (b.id_dien_vien || b.idDienVien || 0) - (a.id_dien_vien || a.idDienVien || 0))

        console.log('✅ Actors loaded:', actors.value.length, 'items')
        console.log('📋 Actors data (sorted by ID desc):', actors.value)
    } catch (error) {
        console.error('❌ Lỗi khi tải dữ liệu diễn viên:', error)
        actors.value = []
    }
}

// Lifecycle
onMounted(() => {
    loadActors()
})
</script>

<style scoped>
.actor-management {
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
    margin: 0 0 8px 0;
    font-size: 28px;
    font-weight: 800;
    color: #000000;
}

.title-icon {
    font-size: 32px;
}

.page-subtitle {
    margin: 0;
    color: #7f8c8d;
    font-size: 16px;
}

.header-actions {
    display: flex;
    gap: 12px;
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
    transition: transform 0.3s ease;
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
    background: linear-gradient(135deg, #667eea, #764ba2);
    border-radius: 12px;
    color: #fff;
}

.stat-content {
    flex: 1;
}

.stat-number {
    font-size: 24px;
    font-weight: 800;
    color: #000000;
    margin-bottom: 4px;
}

.stat-label {
    color: #7f8c8d;
    font-size: 14px;
    font-weight: 600;
}

/* Filters */
.filters-section {
    background: #fff;
    padding: 24px;
    border-radius: 16px;
    margin-bottom: 24px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
    display: flex;
    gap: 24px;
    align-items: end;
    flex-wrap: wrap;
}

.filter-group {
    display: flex;
    flex-direction: column;
    gap: 8px;
}

.filter-label {
    font-weight: 600;
    color: #000000;
    display: flex;
    align-items: center;
    gap: 6px;
}

.input-wrapper {
    position: relative;
}

.filter-input {
    width: 100%;
    padding: 12px 16px 12px 40px;
    border: 2px solid #e2e8f0;
    border-radius: 12px;
    font-size: 14px;
    font-weight: 500;
    color: #000000;
    transition: all 0.3s ease;
    background: #f8f9fa;
}

.filter-input:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    background: #fff;
}

.input-icon {
    position: absolute;
    left: 12px;
    top: 50%;
    transform: translateY(-50%);
    color: #9ca3af;
    font-size: 16px;
}

.filter-select {
    padding: 12px 16px;
    border: 2px solid #e2e8f0;
    border-radius: 12px;
    font-size: 14px;
    font-weight: 500;
    color: #000000;
    background: #f8f9fa;
    transition: all 0.3s ease;
    min-width: 180px;
}

.filter-select:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    background: #fff;
}

/* Table */
.table-container {
    background: #fff;
    border-radius: 16px;
    overflow: auto;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
    margin-bottom: 24px;
}

.actors-table {
    width: 100%;
    border-collapse: collapse;
}

th {
    background: #f8f9fa;
    font-weight: 600;
    color: #000000;
    padding: 16px 12px;
    text-align: left;
    border-bottom: 2px solid #e2e8f0;
    white-space: nowrap;
}

td {
    padding: 16px 12px;
    border-bottom: 1px solid #e2e8f0;
    vertical-align: middle;
    color: #000 !important;
}

tr:hover {
    background: #f8f9fa;
}

/* Actor Avatar */
.actor-avatar {
    width: 50px;
    height: 50px;
    border-radius: 50%;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #e2e8f0;
}

.avatar-img {
    width: 100%;
    height: 100%;
    object-fit: cover;
}

.avatar-placeholder {
    font-size: 24px;
    color: #9ca3af;
}

/* Actor Info */
.actor-info {
    min-width: 200px;
}

.actor-name {
    font-weight: 600;
    color: #000000;
    margin-bottom: 4px;
}

.actor-bio {
    font-size: 12px;
    color: #7f8c8d;
    line-height: 1.4;
}

/* Badges */
.nationality-badge {
    background: #e3f2fd;
    color: #1976d2;
    padding: 4px 8px;
    border-radius: 6px;
    font-size: 12px;
    font-weight: 600;
}

.status-badge {
    padding: 6px 12px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
}

.status-active {
    background: #d4edda;
    color: #155724;
}

.status-inactive {
    background: #f8d7da;
    color: #721c24;
}

.status-default {
    background: #e2e8f0;
    color: #6c757d;
}

.movie-count {
    font-weight: 600;
    color: #000000;
}

/* Actions */
.actions-cell {
    white-space: nowrap;
}

.action-btn {
    background: none;
    border: none;
    padding: 8px;
    margin: 0 2px;
    border-radius: 6px;
    cursor: pointer;
    font-size: 16px;
    transition: all 0.2s ease;
}

.action-btn:hover {
    background: #f8f9fa;
    transform: scale(1.1);
}

.view:hover {
    background: #e3f2fd;
}

.edit:hover {
    background: #fff3e0;
}

.delete:hover {
    background: #ffebee;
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

/* Buttons */
.btn {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 12px 20px;
    border: none;
    border-radius: 12px;
    font-size: 14px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.3s ease;
    text-decoration: none;
}

.btn-primary {
    background: linear-gradient(135deg, #667eea, #764ba2);
    color: #fff;
    box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
}

.btn-primary:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.btn-secondary {
    background: #e2e8f0;
    color: #6c757d;
}

.btn-secondary:hover {
    background: #d1d5db;
}

.btn-clear-filters {
    background: #fef3c7;
    color: #d97706;
}

.btn-clear-filters:hover {
    background: #fde68a;
}

.btn-icon {
    font-size: 16px;
}

/* Modal */
.modal-overlay {
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(0, 0, 0, 0.5);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 1000;
    padding: 20px;
}

.modal-content {
    background: #fff;
    border-radius: 16px;
    width: 90%;
    max-width: 600px;
    max-height: 90vh;
    overflow-y: auto;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}

.modal-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 24px 24px 0;
    border-bottom: 1px solid #e2e8f0;
    margin-bottom: 24px;
}

.modal-header h3 {
    margin: 0;
    font-size: 20px;
    font-weight: 700;
    color: #000000;
}

.close-btn {
    background: none;
    border: none;
    font-size: 20px;
    cursor: pointer;
    color: #9ca3af;
    padding: 4px;
    border-radius: 4px;
    transition: all 0.2s ease;
}

.close-btn:hover {
    background: #f3f4f6;
    color: #6b7280;
}

.modal-body {
    padding: 0 24px;
}

.form-section {
    margin-bottom: 24px;
}

.section-title {
    font-size: 16px;
    font-weight: 600;
    color: #000000;
    margin-bottom: 16px;
    padding-bottom: 8px;
    border-bottom: 2px solid #e2e8f0;
}

.form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 16px;
    margin-bottom: 16px;
}

.form-group {
    display: flex;
    flex-direction: column;
    gap: 6px;
}

.form-group label {
    font-weight: 600;
    color: #000000;
    font-size: 14px;
}

.form-group input,
.form-group select,
.form-group textarea {
    padding: 12px 16px;
    border: 2px solid #e2e8f0;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 500;
    color: #000000;
    transition: all 0.3s ease;
    background: #f8f9fa;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    background: #fff;
}

.form-group textarea {
    resize: vertical;
    min-height: 80px;
}

.info-box {
    background: #e3f2fd;
    border: 1px solid #bbdefb;
    border-radius: 8px;
    padding: 16px;
    display: flex;
    gap: 12px;
    margin-top: 16px;
}

.info-icon {
    font-size: 20px;
    color: #1976d2;
}

.info-text {
    color: #1565c0;
    font-size: 14px;
    line-height: 1.5;
}

.modal-footer {
    display: flex;
    justify-content: flex-end;
    gap: 12px;
    padding: 24px;
    border-top: 1px solid #e2e8f0;
    margin-top: 24px;
}

.loading-spinner {
    width: 16px;
    height: 16px;
    border: 2px solid #fff;
    border-top: 2px solid transparent;
    border-radius: 50%;
    animation: spin 1s linear infinite;
}

@keyframes spin {
    0% {
        transform: rotate(0deg);
    }

    100% {
        transform: rotate(360deg);
    }
}

/* Responsive */
@media (max-width: 768px) {
    .actor-management {
        padding: 16px;
    }

    .page-header {
        flex-direction: column;
        gap: 16px;
        align-items: stretch;
    }

    .stats-grid {
        grid-template-columns: 1fr;
    }

    .filters-section {
        flex-direction: column;
        align-items: stretch;
    }

    .form-row {
        grid-template-columns: 1fr;
    }

    .pagination-container {
        flex-direction: column;
        gap: 16px;
        text-align: center;
    }
}
</style>
