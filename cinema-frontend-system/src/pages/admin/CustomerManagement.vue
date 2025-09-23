<template>
    <div class="employee-page">
        <!-- Header -->
        <div class="page-header">
            <div class="header-content">
                <h1 class="page-title">
                    <span class="header-icon">👥</span>
                    Quản lý Nhân viên
                </h1>
                <p class="page-subtitle">Quản lý và theo dõi tất cả nhân viên và quản lý trong hệ thống</p>
            </div>
            <div class="header-actions">
                <button class="btn btn-secondary" @click="exportExcel">
                    <span class="btn-icon">📊</span>
                    <span class="btn-text">Xuất Excel</span>
                </button>
                <button class="btn btn-primary" @click="showAddModal = true">
                    <span class="btn-icon">➕</span>
                    <span class="btn-text">Thêm nhân viên</span>
                </button>
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-section">
            <div class="stat-card">
                <div class="stat-icon">👥</div>
                <div>
                    <div class="stat-number">{{ totalEmployees }}</div>
                    <div class="stat-label">Tổng nhân viên</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">✅</div>
                <div>
                    <div class="stat-number">{{ activeEmployees }}</div>
                    <div class="stat-label">Đang hoạt động</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">📊</div>
                <div>
                    <div class="stat-number">{{ totalPages }}</div>
                    <div class="stat-label">Trang dữ liệu</div>
                </div>
            </div>
        </div>

        <!-- Filters & Search -->
        <div class="filters-section">
            <div class="filters-header">
                <h3 class="filters-title">
                    <span class="filters-icon">🔍</span>
                    Bộ lọc & Tìm kiếm
                </h3>
                <button class="btn btn-clear-filters" @click="clearFilters" v-if="hasActiveFilters">
                    <span class="btn-icon">🔄</span>
                    <span class="btn-text">Xóa bộ lọc</span>
                </button>
            </div>

            <div class="filters-grid">
                <div class="filter-group">
                    <label class="filter-label">
                        <span class="filter-icon">🔍</span>
                        Tìm kiếm nhân viên
                    </label>
                    <div class="input-wrapper">
                        <input v-model="searchQuery" class="filter-input"
                            placeholder="Nhập tên nhân viên, số điện thoại, CCCD..." />
                        <span class="input-icon">🔍</span>
                    </div>
                </div>

                <div class="filter-group">
                    <label class="filter-label">
                        <span class="filter-icon">🏷️</span>
                        Chức vụ
                    </label>
                    <div class="select-wrapper">
                        <select v-model="positionFilter" class="filter-select">
                            <option value="">Tất cả chức vụ</option>
                            <option value="THU_NGAN">Thu ngân</option>
                            <option value="SOAT_VE">Soát vé</option>
                            <option value="BAN_BAP_NUOC">Bán bắp nước</option>
                            <option value="ONLINE_SUPPORT">Hỗ trợ online</option>
                        </select>
                        <span class="select-arrow">▼</span>
                    </div>
                </div>

                <div class="filter-group">
                    <label class="filter-label">
                        <span class="filter-icon">🏷️</span>
                        Trạng thái
                    </label>
                    <div class="select-wrapper">
                        <select v-model="statusFilter" class="filter-select">
                            <option value="">Tất cả trạng thái</option>
                            <option value="ACTIVE">Hoạt động</option>
                            <option value="INACTIVE">Không hoạt động</option>
                        </select>
                        <span class="select-arrow">▼</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Table -->
        <div class="table-container">
            <table v-if="paginatedEmployees.length">
                <thead>
                    <tr>
                        <th>STT</th>
                        <th>Họ và tên</th>
                        <th>Email</th>
                        <th>Số điện thoại</th>
                        <th>Giới tính</th>
                        <th>Ngày sinh</th>
                        <th>Hạng thành viên</th>
                        <th>Điểm tích lũy</th>
                        <th>Số lần mua</th>
                        <th>Tổng tiền đã mua</th>
                        <th>Trạng thái</th>
                    </tr>
                </thead>
                <tbody>
                    <tr v-for="(employee, index) in paginatedEmployees" :key="employee.id">
                        <td>{{ (currentPage - 1) * pageSize + index + 1 }}</td>
                        <td>
                            <div class="user-info">
                                <div class="user-avatar">👤</div>
                                <div class="user-details">
                                    <div class="username">{{ getEmployeeName(employee) }}</div>
                                </div>
                            </div>
                        </td>
                        <td>{{ employee.email || 'N/A' }}</td>
                        <td>{{ employee.soDienThoai || 'N/A' }}</td>
                        <td>{{ formatGender(employee.gioiTinh) }}</td>
                        <td>{{ formatDate(employee.ngaySinh) }}</td>
                        <td>{{ employee.hangThanhVien || 'N/A' }}</td>
                        <td>{{ employee.diemTichLuy ?? 0 }}</td>
                        <td>{{ employee.soLanMuaVe ?? 0 }}</td>
                        <td>{{ formatCurrency(employee.tongTienDaMua) }}</td>
                        <td>
                            <span :class="['status-badge', getStatusClass(employee.trangThai)]">
                                {{ formatStatus(employee.trangThai) }}
                            </span>
                        </td>
                    </tr>
                </tbody>
            </table>
            <p v-else class="loading-state">Đang tải dữ liệu...</p>
        </div>

        <!-- Pagination -->
        <div class="pagination-section" v-if="totalPages > 1">
            <div class="pagination-info">
                Hiển thị {{ paginatedEmployees.length }} khách hàng trên tổng số {{ filteredEmployees.length }} khách
                hàng
            </div>
            <div class="pagination-controls">
                <button class="pagination-btn" @click="goToPage(1)" :disabled="currentPage === 1">
                    ⏮️ Trang đầu
                </button>
                <button class="pagination-btn" @click="prevPage" :disabled="currentPage === 1">
                    ⬅️ Trang trước
                </button>
                <span class="page-numbers">
                    <button v-for="page in visiblePages" :key="page" class="page-btn"
                        :class="{ active: page === currentPage }" @click="goToPage(page)">
                        {{ page }}
                    </button>
                </span>
                <button class="pagination-btn" @click="nextPage" :disabled="currentPage === totalPages">
                    Trang sau ➡️
                </button>
                <button class="pagination-btn" @click="goToPage(totalPages)" :disabled="currentPage === totalPages">
                    Trang cuối ⏭️
                </button>
            </div>
        </div>

        <!-- Modal Thêm nhân viên -->
        <div v-if="showAddModal" class="modal-overlay" @click.self="closeAddModal">
            <div class="modal-content">
                <div class="modal-header">
                    <h3>Thêm nhân viên mới</h3>
                    <button class="modal-close" @click="closeAddModal">✕</button>
                </div>
                <div class="modal-body">
                    <form @submit.prevent="submitAddEmployee">
                        <!-- Thông tin cá nhân -->
                        <div class="form-section">
                            <h4 class="section-title">Thông tin cá nhân</h4>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Họ và tên *</label>
                                    <input v-model="newEmployee.fullName" type="text" required
                                        placeholder="Nhập họ và tên" />
                                </div>
                                <div class="form-group">
                                    <label>Giới tính *</label>
                                    <select v-model="newEmployee.gender" required>
                                        <option value="">Chọn giới tính</option>
                                        <option value="NAM">Nam</option>
                                        <option value="NU">Nữ</option>
                                        <option value="KHAC">Khác</option>
                                    </select>
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Ngày sinh *</label>
                                    <input v-model="newEmployee.birthDate" type="text" required placeholder="YYYY-MM-DD"
                                        pattern="[0-9]{4}-[0-9]{2}-[0-9]{2}"
                                        title="Nhập ngày theo định dạng YYYY-MM-DD (ví dụ: 2005-11-28)"
                                        @input="formatDateInput($event, 'birthDate')" />
                                </div>
                                <div class="form-group">
                                    <label>CCCD *</label>
                                    <input v-model="newEmployee.cccd" type="text" required placeholder="Nhập số CCCD" />
                                </div>
                            </div>
                        </div>

                        <!-- Thông tin liên hệ -->
                        <div class="form-section">
                            <h4 class="section-title">Thông tin liên hệ</h4>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Số điện thoại *</label>
                                    <input v-model="newEmployee.phone" type="tel" required
                                        placeholder="Nhập số điện thoại" />
                                </div>
                                <div class="form-group">
                                    <label>Email *</label>
                                    <input v-model="newEmployee.email" type="email" required placeholder="Nhập email" />
                                </div>
                            </div>
                        </div>

                        <!-- Thông tin công việc -->
                        <div class="form-section">
                            <h4 class="section-title">Thông tin công việc</h4>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Ngày vào làm *</label>
                                    <input v-model="newEmployee.startDate" type="text" required placeholder="YYYY-MM-DD"
                                        pattern="[0-9]{4}-[0-9]{2}-[0-9]{2}"
                                        title="Nhập ngày theo định dạng YYYY-MM-DD (ví dụ: 2025-09-20)"
                                        @input="formatDateInput($event, 'startDate')" />
                                </div>
                                <div class="form-group">
                                    <label>Rạp chiếu *</label>
                                    <select v-model="newEmployee.cinemaId" required>
                                        <option value="">Chọn rạp chiếu</option>
                                        <option v-for="branch in branches" :key="branch.idRapChieu"
                                            :value="branch.idRapChieu">
                                            {{ branch.tenRapChieu }}
                                        </option>
                                    </select>
                                </div>
                            </div>
                        </div>

                        <!-- Thông báo về ID -->
                        <div class="info-box">
                            <div class="info-icon">ℹ️</div>
                            <div class="info-text">
                                <strong>Lưu ý:</strong> Sau khi thêm nhân viên, hệ thống sẽ tự động tạo ID nhân viên từ
                                database.
                                <br><strong>📧 Email:</strong> Hệ thống sẽ tự động gửi email thông báo với thông tin tài
                                khoản đến nhân viên.
                                <br>Nhân viên cần sử dụng ID này để đăng ký tài khoản trước khi có thể đăng nhập.
                            </div>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" @click="closeAddModal">Hủy</button>
                    <button type="button" class="btn btn-primary" @click="submitAddEmployee" :disabled="isSubmitting">
                        <span v-if="isSubmitting" class="loading-spinner"></span>
                        {{ isSubmitting ? 'Đang thêm...' : 'Thêm nhân viên' }}
                    </button>
                </div>
            </div>
        </div>

        <!-- Modal Chỉnh sửa nhân viên -->
        <div v-if="showEditModal" class="modal-overlay" @click.self="closeEditModal">
            <div class="modal-content">
                <div class="modal-header">
                    <h3>Chỉnh sửa nhân viên</h3>
                    <button class="modal-close" @click="closeEditModal">✕</button>
                </div>
                <div class="modal-body">
                    <form @submit.prevent="submitEditEmployee">
                        <!-- Thông tin cá nhân -->
                        <div class="form-section">
                            <h4>📋 Thông tin cá nhân</h4>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Tên nhân viên *</label>
                                    <input v-model="editingEmployee.hoTen" type="text" placeholder="Nhập tên nhân viên"
                                        required />
                                </div>
                                <div class="form-group">
                                    <label>Email *</label>
                                    <input v-model="editingEmployee.email" type="email" placeholder="Nhập email"
                                        required />
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Số điện thoại *</label>
                                    <input v-model="editingEmployee.soDienThoai" type="tel" placeholder="0xxxxxxxxx"
                                        required />
                                </div>
                                <div class="form-group">
                                    <label>Giới tính</label>
                                    <select v-model="editingEmployee.gioiTinh">
                                        <option value="">Chọn giới tính</option>
                                        <option value="Nam">Nam</option>
                                        <option value="Nu">Nữ</option>
                                        <option value="Khac">Khác</option>
                                    </select>
                                </div>
                            </div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label>Ngày sinh</label>
                                    <input v-model="editingEmployee.ngaySinh" type="text" placeholder="YYYY-MM-DD"
                                        pattern="[0-9]{4}-[0-9]{2}-[0-9]{2}" title="Định dạng: YYYY-MM-DD" />
                                </div>
                            </div>
                        </div>

                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" @click="closeEditModal">Hủy</button>
                    <button type="button" class="btn btn-primary" @click="submitEditEmployee" :disabled="isSubmitting">
                        <span v-if="isSubmitting" class="loading-spinner"></span>
                        {{ isSubmitting ? 'Đang cập nhật...' : 'Cập nhật' }}
                    </button>
                </div>
            </div>
        </div>
    </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { fetchCustomers } from '@/services/userService'
import { fetchBranches } from '@/services/branchService'
import { resetEmployeePassword, testResetPasswordEndpoints } from '@/services/resetPasswordService'
import axios from 'axios'

const customers = ref([])
const employees = ref([])
const branches = ref([])
const currentPage = ref(1)
const pageSize = 10
const searchQuery = ref('')
const positionFilter = ref('')
const statusFilter = ref('')
const showAddModal = ref(false)
const showEditModal = ref(false)
const isSubmitting = ref(false)
const editingEmployee = ref({})
const originalEmployee = ref({})

// Form data cho thêm nhân viên
const newEmployee = ref({
    fullName: '',
    gender: '',
    birthDate: '',
    cccd: '',
    phone: '',
    email: '',
    startDate: '',
    cinemaId: ''
})

// Filter employees (rendering uses employees list). We'll feed employees with normalized customers
const filteredEmployees = computed(() => {
    let filtered = employees.value

    if (searchQuery.value) {
        const q = searchQuery.value.toLowerCase()
        filtered = filtered.filter(emp =>
            getEmployeeName(emp).toLowerCase().includes(q)
            || (emp.soDienThoai || '').toLowerCase().includes(q)
            || (emp.cccd || '').toLowerCase().includes(q)
        )
        console.log('🔍 Sau khi tìm kiếm:', filtered.length, 'query:', q)
    }

    if (positionFilter.value) {
        filtered = filtered.filter(emp => {
            const position = (emp.chucVu || '').toUpperCase()
            return position === positionFilter.value.toUpperCase()
        })
        console.log('🔍 Sau khi lọc chức vụ:', filtered.length, 'positionFilter:', positionFilter.value)
    }

    if (statusFilter.value) {
        filtered = filtered.filter(emp => {
            const status = (emp.trangThai || '').toUpperCase()
            if (statusFilter.value === 'ACTIVE') {
                return status === 'ACTIVE' || status === 'HOAT_DONG'
            } else if (statusFilter.value === 'INACTIVE') {
                return status === 'INACTIVE' || status === 'KHONG_HOAT_DONG'
            }
            return status === statusFilter.value
        })
        console.log('🔍 Sau khi lọc status:', filtered.length, 'statusFilter:', statusFilter.value)
    }

    console.log('🔍 Kết quả cuối cùng:', filtered.length)
    return filtered
})

const paginatedEmployees = computed(() => {
    const start = (currentPage.value - 1) * pageSize
    return filteredEmployees.value.slice(start, start + pageSize)
})

const totalPages = computed(() => Math.ceil(filteredEmployees.value.length / pageSize))

const visiblePages = computed(() => {
    const pages = []
    const maxVisible = 5
    let start = Math.max(1, currentPage.value - 2)
    let end = Math.min(totalPages.value, start + maxVisible - 1)
    if (end - start < maxVisible - 1) start = Math.max(1, end - maxVisible + 1)
    for (let i = start; i <= end; i++) pages.push(i)
    return pages
})

// Stats - Sửa logic để hiển thị đúng
const activeEmployees = computed(() => {
    const active = employees.value.filter(emp => {
        const status = (emp.trangThai || emp.status || '').toUpperCase()
        return status === 'ACTIVE' || status === 'HOAT_DONG'
    }).length
    console.log('📊 Active employees count:', active)
    return active
})

// Tổng nhân viên = tất cả nhân viên (không phân biệt role)
const totalEmployees = computed(() => {
    const total = employees.value.length
    console.log('📊 Total employees count:', total)
    return total
})


// Helper functions
function normalizeRole(role) {
    if (!role) return ''
    const lower = role.toString().toLowerCase()
    const noAccent = lower
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .replace(/đ/g, 'd')
    return noAccent.replace(/\s+/g, '_')
}

function isEmployeeRole(role) {
    const r = normalizeRole(role)
    return ['admin', 'manager', 'quan_ly', 'nhan_vien', 'employee', 'staff'].includes(r)
}

function isManagerRole(role) {
    const r = normalizeRole(role)
    return ['admin', 'manager', 'quan_ly'].includes(r)
}

function formatRole(role) {
    if (!role) {
        console.log('⚠️ Role is null/undefined, using default: Nhân viên')
        return 'Nhân viên' // Mặc định là nhân viên thay vì N/A
    }

    // Xử lý ID số từ database
    if (typeof role === 'number' || !isNaN(role)) {
        const roleId = parseInt(role)
        const roleIdMap = {
            1: 'Quản lý',    // ADMIN
            2: 'Nhân viên',  // EMPLOYEE
            3: 'Khách hàng'  // CUSTOMER (nếu có)
        }
        const formatted = roleIdMap[roleId] || `ID ${roleId}`
        console.log(`🔍 Format role ID: ${roleId} -> "${formatted}"`)
        return formatted
    }

    // Xử lý string từ API
    const roleUpper = role.toUpperCase()
    const roleMap = {
        // Vai trò hệ thống (System Role) - quyền hạn
        'ADMIN': 'Quản lý',
        'MANAGER': 'Quản lý',
        'QUAN_LY': 'Quản lý',
        'EMPLOYEE': 'Nhân viên',
        'STAFF': 'Nhân viên',
        'NHAN_VIEN': 'Nhân viên',
        'CUSTOMER': 'Khách hàng',
        'KHACH_HANG': 'Khách hàng'
    }
    const formatted = roleMap[roleUpper] || role
    console.log(`🔍 Format role string: "${role}" -> "${formatted}"`)
    return formatted
}

function formatPosition(position) {
    if (!position) {
        return 'N/A'
    }
    const positionUpper = position.toUpperCase()
    const positionMap = {
        // Chức vụ (Position) - công việc cụ thể
        'THU_NGAN': 'Thu ngân',
        'THU NGÂN': 'Thu ngân',
        'SOAT_VE': 'Soát vé',
        'BAN_BAP_NUOC': 'Bán bắp nước',
        'ONLINE_SUPPORT': 'Hỗ trợ online'
    }
    const formatted = positionMap[positionUpper] || position
    console.log(`🔍 Format position: "${position}" -> "${formatted}"`)
    return formatted
}

function formatStatus(status) {
    if (!status) return 'N/A'
    const statusUpper = status.toUpperCase()
    const statusMap = {
        'ACTIVE': 'Hoạt động',
        'INACTIVE': 'Không hoạt động',
        'HOAT_DONG': 'Hoạt động',
        'KHONG_HOAT_DONG': 'Không hoạt động',
        'active': 'Hoạt động',
        'inactive': 'Không hoạt động',
        'hoạt động': 'Hoạt động',
        'không hoạt động': 'Không hoạt động'
    }
    return statusMap[statusUpper] || statusMap[status.toLowerCase()] || status
}

function getRoleClass(role) {
    if (!role) return 'role-default'

    // Xử lý ID số từ database
    if (typeof role === 'number' || !isNaN(role)) {
        const roleId = parseInt(role)
        if (roleId === 1) return 'role-manager'  // ADMIN
        return 'role-employee'  // EMPLOYEE hoặc CUSTOMER
    }

    // Xử lý string từ API
    const roleLower = role.toLowerCase()
    if (['admin', 'manager', 'quản lý'].includes(roleLower)) return 'role-manager'
    return 'role-employee'
}

function getPositionClass(position) {
    if (!position) return 'position-default'
    const positionUpper = position.toUpperCase()
    if (positionUpper === 'THU_NGAN') return 'position-cashier'
    if (positionUpper === 'SOAT_VE') return 'position-checker'
    if (positionUpper === 'BAN_BAP_NUOC') return 'position-sales'
    if (positionUpper === 'ONLINE_SUPPORT') return 'position-support'
    return 'position-default'
}

function getStatusClass(status) {
    if (!status) return 'status-default'
    const statusUpper = status.toUpperCase()
    if (statusUpper === 'ACTIVE' || statusUpper === 'HOAT_DONG' || status.toLowerCase() === 'hoạt động') return 'status-active'
    return 'status-inactive'
}

function formatDate(dateStr) {
    if (!dateStr) return 'N/A'
    try {
        return new Date(dateStr).toLocaleDateString('vi-VN')
    } catch {
        return 'N/A'
    }
}

function formatDateForExcel(dateStr) {
    if (!dateStr || dateStr === 'N/A') return ''
    try {
        const date = new Date(dateStr)
        if (isNaN(date.getTime())) return ''
        // Format cho Excel: YYYY-MM-DD
        return date.toISOString().split('T')[0]
    } catch {
        return ''
    }
}

function formatGender(gender) {
    if (!gender) return 'N/A'
    const genderMap = {
        'NAM': 'Nam',
        'NU': 'Nữ',
        'KHAC': 'Khác',
        'Nam': 'Nam',
        'Nữ': 'Nữ',
        'Khác': 'Khác'
    }
    return genderMap[gender] || gender
}

function formatCinema(cinemaId) {
    if (!cinemaId) return 'N/A'
    const cinemaMap = {
        '1': 'Cinema Center Hà Nội',
        '2': 'Cinema Center Sài Gòn',
        '3': 'Rạp CGV Aeon Mall',
        '4': 'Rạp CGV Crescent Mall',
        '5': 'Rạp CGV Landmark 81',
        1: 'Cinema Center Hà Nội',
        2: 'Cinema Center Sài Gòn',
        3: 'Rạp CGV Aeon Mall',
        4: 'Rạp CGV Crescent Mall',
        5: 'Rạp CGV Landmark 81'
    }
    return cinemaMap[cinemaId] || `Rạp ${cinemaId}`
}

// Pagination
function goToPage(page) {
    if (page >= 1 && page <= totalPages.value) currentPage.value = page
}

function nextPage() {
    if (currentPage.value < totalPages.value) currentPage.value++
}

function prevPage() {
    if (currentPage.value > 1) currentPage.value--
}

// Filters
const hasActiveFilters = computed(() => {
    return searchQuery.value || positionFilter.value || statusFilter.value
})

function clearFilters() {
    searchQuery.value = ''
    positionFilter.value = ''
    statusFilter.value = ''
}

// Actions
function exportExcel() {
    try {
        console.log('📊 Bắt đầu xuất Excel...')
        console.log('📊 Số lượng nhân viên:', filteredEmployees.value.length)

        // Tạo dữ liệu Excel
        const data = filteredEmployees.value.map((emp, index) => ({
            'STT': index + 1,
            'Ho va ten': getEmployeeName(emp),
            'Email': emp.email || 'N/A',
            'So dien thoai': emp.soDienThoai || emp.phone || 'N/A',
            'Gioi tinh': formatGender(emp.gioiTinh),
            'Ngay sinh': formatDateForExcel(emp.ngaySinh),
            'CCCD': emp.cccd || 'N/A',
            'Ngay vao lam': formatDateForExcel(emp.ngayVaoLam),
            'Rap chieu': formatCinema(emp.idRapChieu),
            'Chuc vu': formatPosition(emp.chucVu),
            'Trang thai': formatStatus(emp.trangThai || emp.status)
        }))

        console.log('📊 Dữ liệu Excel:', data.slice(0, 3)) // Log 3 dòng đầu để debug

        // Tạo CSV content với encoding UTF-8 BOM để hiển thị tiếng Việt đúng
        const headers = Object.keys(data[0] || {})
        const csvContent = [
            headers.join(','),
            ...data.map(row => headers.map(header => {
                const value = row[header] || ''
                // Escape quotes và wrap trong quotes
                return `"${String(value).replace(/"/g, '""')}"`
            }).join(','))
        ].join('\n')

        console.log('📊 CSV content length:', csvContent.length)

        // Tạo và download file với encoding UTF-8 BOM
        const BOM = '\uFEFF'
        const blob = new Blob([BOM + csvContent], {
            type: 'text/csv;charset=utf-8;'
        })

        const link = document.createElement('a')
        const url = URL.createObjectURL(blob)
        link.setAttribute('href', url)

        // Tên file với timestamp
        const timestamp = new Date().toISOString().split('T')[0]
        link.setAttribute('download', `danh_sach_nhan_vien_${timestamp}.csv`)

        link.style.visibility = 'hidden'
        document.body.appendChild(link)
        link.click()
        document.body.removeChild(link)
        URL.revokeObjectURL(url)

        console.log('✅ Xuất Excel thành công!')
        alert(`✅ Xuất Excel thành công!\n\n📊 Đã xuất ${filteredEmployees.value.length} nhân viên\n📁 File: danh_sach_nhan_vien_${timestamp}.csv`)

    } catch (error) {
        console.error('❌ Lỗi khi xuất Excel:', error)
        console.error('❌ Error details:', error.stack)
        alert('❌ Lỗi khi xuất Excel: ' + error.message)
    }
}

// Modal functions
function closeAddModal() {
    showAddModal.value = false
    resetForm()
}

function resetForm() {
    newEmployee.value = {
        fullName: '',
        gender: '',
        birthDate: '',
        cccd: '',
        phone: '',
        email: '',
        startDate: '',
        cinemaId: ''
    }
}

// Hàm format date input để hiển thị YYYY-MM-DD và kiểm tra tính hợp lệ
function formatDateInput(event, fieldName) {
    let value = event.target.value

    // Xóa tất cả ký tự không phải số
    value = value.replace(/\D/g, '')

    // Format theo YYYY-MM-DD
    if (value.length >= 4) {
        value = value.substring(0, 4) + '-' + value.substring(4)
    }
    if (value.length >= 7) {
        value = value.substring(0, 7) + '-' + value.substring(7, 9)
    }

    // Giới hạn độ dài
    if (value.length > 10) {
        value = value.substring(0, 10)
    }

    // Kiểm tra tính hợp lệ nếu đã đủ 10 ký tự (YYYY-MM-DD)
    if (value.length === 10) {
        const parts = value.split('-')
        if (parts.length === 3) {
            const year = parseInt(parts[0])
            const month = parseInt(parts[1])
            const day = parseInt(parts[2])

            // Kiểm tra phạm vi tháng (1-12)
            if (month < 1 || month > 12) {
                // Hiển thị lỗi
                event.target.style.borderColor = '#ef4444'
                event.target.title = `Tháng không hợp lệ: ${month}. Tháng phải từ 1-12.`
                return
            }

            // Kiểm tra phạm vi ngày (1-31)
            if (day < 1 || day > 31) {
                // Hiển thị lỗi
                event.target.style.borderColor = '#ef4444'
                event.target.title = `Ngày không hợp lệ: ${day}. Ngày phải từ 1-31.`
                return
            }

            // Kiểm tra ngày hợp lệ với tháng
            const date = new Date(year, month - 1, day)
            if (date.getFullYear() !== year || date.getMonth() !== month - 1 || date.getDate() !== day) {
                // Hiển thị lỗi
                event.target.style.borderColor = '#ef4444'
                event.target.title = `Ngày không tồn tại: ${day}/${month}/${year}`
                return
            }

            // Ngày hợp lệ - reset style
            event.target.style.borderColor = '#e2e8f0'
            event.target.title = 'Ngày hợp lệ'
        }
    }

    // Cập nhật giá trị
    newEmployee.value[fieldName] = value
    event.target.value = value
}

async function submitAddEmployee() {
    // Validation
    if (!newEmployee.value.fullName || !newEmployee.value.email || !newEmployee.value.phone ||
        !newEmployee.value.gender || !newEmployee.value.birthDate || !newEmployee.value.cccd ||
        !newEmployee.value.startDate || !newEmployee.value.cinemaId) {
        alert('❌ Vui lòng điền đầy đủ thông tin bắt buộc!')
        return
    }

    isSubmitting.value = true
    try {
        // Hàm convert gender format để match database constraint
        function convertGenderFormat(gender) {
            if (!gender) return ''

            // Thử các format khác nhau để match database constraint
            switch (gender) {
                case 'NAM':
                    return 'Nam'  // Không dấu
                case 'NU':
                    return 'Nu'   // Không dấu
                case 'KHAC':
                    return 'Khac' // Không dấu
                default:
                    console.warn(`Unknown gender format: ${gender}`)
                    return gender
            }
        }

        // Hàm convert date để đảm bảo format DD/MM/YYYY (backend expect format này)
        function convertDateFormat(dateStr) {
            if (!dateStr) return ''

            // Nếu đã là YYYY-MM-DD thì convert sang DD/MM/YYYY
            if (dateStr.includes('-') && dateStr.length === 10) {
                const parts = dateStr.split('-')
                if (parts.length === 3) {
                    const year = parseInt(parts[0])
                    const month = parseInt(parts[1])
                    const day = parseInt(parts[2])

                    // Kiểm tra tính hợp lệ
                    if (isNaN(year) || isNaN(month) || isNaN(day)) {
                        console.warn(`Invalid date parts: ${dateStr}`)
                        return ''
                    }

                    if (month < 1 || month > 12 || day < 1 || day > 31) {
                        console.warn(`Invalid month/day range: ${dateStr}`)
                        return ''
                    }

                    // Kiểm tra ngày có tồn tại không
                    const date = new Date(year, month - 1, day)
                    if (date.getFullYear() === year && date.getMonth() === month - 1 && date.getDate() === day) {
                        // Convert YYYY-MM-DD sang DD/MM/YYYY
                        return `${day.toString().padStart(2, '0')}/${month.toString().padStart(2, '0')}/${year}`
                    } else {
                        console.warn(`Date does not exist: ${dateStr}`)
                        return ''
                    }
                }
            }

            // Nếu đã là DD/MM/YYYY thì kiểm tra tính hợp lệ
            if (dateStr.includes('/')) {
                const parts = dateStr.split('/')
                if (parts.length === 3) {
                    const [day, month, year] = parts
                    const parsedYear = parseInt(year)
                    const parsedMonth = parseInt(month)
                    const parsedDay = parseInt(day)

                    // Kiểm tra tính hợp lệ
                    if (isNaN(parsedYear) || isNaN(parsedMonth) || isNaN(parsedDay)) {
                        console.warn(`Invalid date parts in DD/MM/YYYY: ${dateStr}`)
                        return ''
                    }

                    if (parsedMonth < 1 || parsedMonth > 12 || parsedDay < 1 || parsedDay > 31) {
                        console.warn(`Invalid month/day range in DD/MM/YYYY: ${dateStr}`)
                        return ''
                    }

                    // Kiểm tra ngày có tồn tại không
                    const date = new Date(parsedYear, parsedMonth - 1, parsedDay)
                    if (date.getFullYear() === parsedYear && date.getMonth() === parsedMonth - 1 && date.getDate() === parsedDay) {
                        return dateStr // Đã đúng format DD/MM/YYYY
                    } else {
                        console.warn(`Date does not exist in DD/MM/YYYY: ${dateStr}`)
                        return ''
                    }
                }
            }

            // Nếu là Date object
            if (dateStr instanceof Date) {
                const day = dateStr.getDate().toString().padStart(2, '0')
                const month = (dateStr.getMonth() + 1).toString().padStart(2, '0')
                const year = dateStr.getFullYear()
                return `${day}/${month}/${year}`
            }

            console.warn(`Invalid date format: ${dateStr}`)
            return ''
        }

        // Kiểm tra tính hợp lệ của ngày trước khi gửi
        const birthDateConverted = convertDateFormat(newEmployee.value.birthDate)
        const startDateConverted = convertDateFormat(newEmployee.value.startDate)
        const genderConverted = convertGenderFormat(newEmployee.value.gender)

        if (!birthDateConverted) {
            alert('❌ Ngày sinh không hợp lệ! Vui lòng kiểm tra lại.')
            isSubmitting.value = false
            return
        }

        if (!startDateConverted) {
            alert('❌ Ngày vào làm không hợp lệ! Vui lòng kiểm tra lại.')
            isSubmitting.value = false
            return
        }

        if (!genderConverted) {
            alert('❌ Giới tính không hợp lệ! Vui lòng kiểm tra lại.')
            isSubmitting.value = false
            return
        }

        // Payload cho endpoint /api/employees/addEmployee
        const employeeData = {
            tenNhanVien: newEmployee.value.fullName,
            tenDangNhap: `emp_${Date.now()}`, // Tạo username tự động
            matKhau: '123456', // Mật khẩu mặc định
            email: newEmployee.value.email,
            soDienThoai: newEmployee.value.phone,
            ngaySinh: birthDateConverted, // Convert date format
            gioiTinh: genderConverted, // Convert gender format
            cccd: newEmployee.value.cccd,
            ngayVaoLam: startDateConverted, // Convert date format
            idRapChieu: newEmployee.value.cinemaId,
            chucVu: 'THU_NGAN', // Mặc định là thu ngân
            idVaiTro: 2 // ID vai trò nhân viên
        }

        console.log('🔄 Gửi dữ liệu nhân viên lên API:', employeeData)
        console.log('📅 Ngày sinh gốc (YYYY-MM-DD):', newEmployee.value.birthDate)
        console.log('📅 Ngày sinh đã convert (DD/MM/YYYY):', birthDateConverted)
        console.log('📅 Ngày vào làm gốc (YYYY-MM-DD):', newEmployee.value.startDate)
        console.log('📅 Ngày vào làm đã convert (DD/MM/YYYY):', startDateConverted)
        console.log('👤 Giới tính gốc:', newEmployee.value.gender)
        console.log('👤 Giới tính đã convert:', genderConverted)
        console.log('🔍 Full employeeData object:', JSON.stringify(employeeData, null, 2))

        // Lấy token admin từ localStorage
        const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
        const token = userInfo.token

        console.log('🔑 Token admin:', token ? 'Có token' : 'Không có token')

        // Sử dụng endpoint đúng - ưu tiên /api/auth/register-employee
        const addEndpoints = [
            'http://localhost:8080/api/auth/register-employee',
            'http://localhost:8080/api/employees/addEmployee',
            'http://localhost:8080/api/user/add'
        ]

        let response
        let usedEndpoint = ''

        for (const endpoint of addEndpoints) {
            try {
                console.log(`🔄 Thử endpoint: ${endpoint}`)
                response = await axios.post(endpoint, employeeData, {
                    headers: {
                        'Authorization': token ? `Bearer ${token}` : undefined,
                        'Content-Type': 'application/json',
                        'Access-Control-Allow-Origin': '*',
                        'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
                        'Access-Control-Allow-Headers': 'Content-Type, Authorization'
                    }
                })
                usedEndpoint = endpoint
                console.log(`✅ Thành công với endpoint: ${endpoint}`)
                break
            } catch (endpointError) {
                console.log(`❌ Endpoint ${endpoint} thất bại:`, endpointError.response?.status)
                console.log(`❌ Error details:`, endpointError.response?.data)
                console.log(`❌ Error message:`, endpointError.message)
                console.log(`❌ Full error:`, endpointError)
            }
        }

        if (!response) {
            throw new Error('Tất cả endpoint thêm nhân viên đều thất bại')
        }
        console.log('✅ Response từ API:', response)

        // Lấy ID từ response message
        const responseMessage = response.data
        const employeeIdMatch = responseMessage.match(/ID: (\d+)/)

        // Gửi email cho nhân viên mới
        if (employeeIdMatch) {
            const employeeId = employeeIdMatch[1]
            console.log('📧 Gửi email cho nhân viên mới với ID:', employeeId)

            try {
                await sendEmployeeRegistrationEmail({
                    id: employeeId,
                    tenNhanVien: newEmployee.value.fullName,
                    email: newEmployee.value.email,
                    tenDangNhap: employeeData.tenDangNhap,
                    matKhau: employeeData.matKhau
                })
                console.log('✅ Email đã được gửi thành công')
            } catch (emailError) {
                console.error('❌ Lỗi khi gửi email:', emailError)
                // Không throw error vì nhân viên đã được tạo thành công
            }
        }
        const employeeId = employeeIdMatch ? employeeIdMatch[1] : null

        console.log('✅ ID nhân viên từ database:', employeeId)

        if (!employeeId) {
            throw new Error('Không nhận được ID nhân viên từ server')
        }

        // Gửi email với ID từ database
        const emailSent = await sendRegistrationEmail(newEmployee.value.email, employeeId, newEmployee.value.fullName)

        // Thêm nhân viên mới vào danh sách hiển thị
        const newEmployeeData = {
            id: employeeId,
            tenDangNhap: `emp_${employeeId}`, // Tạm thời tạo username
            hoTen: newEmployee.value.fullName,
            email: newEmployee.value.email,
            soDienThoai: newEmployee.value.phone,
            vaiTro: 'EMPLOYEE', // Mặc định là nhân viên
            trangThai: 'ACTIVE', // Mặc định là hoạt động
            gioiTinh: newEmployee.value.gender,
            ngaySinh: newEmployee.value.birthDate,
            cccd: newEmployee.value.cccd,
            ngayVaoLam: newEmployee.value.startDate,
            idRapChieu: newEmployee.value.cinemaId
        }

        // Thêm vào đầu danh sách
        employees.value.unshift(newEmployeeData)

        // Thông báo kết quả
        let successMessage = `✅ Thêm nhân viên thành công!\n\n📧 ID nhân viên: ${employeeId}\n📧 Email: ${newEmployee.value.email}\n\n`

        if (emailSent) {
            successMessage += `✅ Email đã được gửi thành công đến nhân viên!\n\n`
        } else {
            successMessage += `⚠️ Email chưa được gửi tự động. Vui lòng kiểm tra console để xem thông tin cần gửi thủ công.\n\n`
        }

        successMessage += `Nhân viên cần sử dụng ID này để đăng ký tài khoản.`

        alert(successMessage)
        closeAddModal()
    } catch (error) {
        console.error('❌ Lỗi khi thêm nhân viên:', error)

        let errorMessage = '❌ Lỗi khi thêm nhân viên!'
        if (error.response?.status === 403) {
            errorMessage = '❌ Lỗi 403: Không có quyền thêm nhân viên. Vui lòng kiểm tra quyền admin.'
        } else if (error.response?.status === 400) {
            errorMessage = '❌ Lỗi 400: Dữ liệu không hợp lệ. Vui lòng kiểm tra lại thông tin.'
        } else if (error.response?.status === 409) {
            errorMessage = '❌ Lỗi 409: Email hoặc CCCD đã tồn tại trong hệ thống.'
        } else if (error.response?.data?.message) {
            errorMessage = `❌ ${error.response.data.message}`
        } else if (error.message) {
            errorMessage = `❌ ${error.message}`
        }

        alert(errorMessage)
    } finally {
        isSubmitting.value = false
    }
}

// Mock: Gửi email với ID đăng ký (ID từ database)
async function sendRegistrationEmail(email, employeeId, fullName) {
    console.log(`📧 Gửi email đến: ${email}`)
    console.log(`📧 ID nhân viên: ${employeeId}`)
    console.log(`📧 Tên nhân viên: ${fullName}`)

    // Mock email content
    const emailContent = {
        to: email,
        subject: 'ID Đăng ký tài khoản nhân viên - Cinema System',
        body: `
            <h2>Chào mừng bạn đến với hệ thống quản lý rạp chiếu phim!</h2>
            <p>Xin chào <strong>${fullName}</strong>,</p>
            <p>Bạn đã được thêm vào hệ thống với vai trò nhân viên. Để hoàn tất việc đăng ký tài khoản, vui lòng sử dụng ID nhân viên sau:</p>
            <div style="background: #f0f0f0; padding: 15px; border-radius: 5px; margin: 20px 0;">
                <h3 style="color: #333; margin: 0;">ID Nhân viên: <span style="color: #007bff; font-weight: bold;">${employeeId}</span></h3>
            </div>
            <p><strong>Hướng dẫn đăng ký:</strong></p>
            <ol>
                <li>Truy cập trang đăng ký nhân viên</li>
                <li>Nhập ID nhân viên: <strong>${employeeId}</strong></li>
                <li>Điền thông tin tài khoản (tên đăng nhập, mật khẩu)</li>
                <li>Hoàn tất đăng ký và đăng nhập</li>
            </ol>
            <p>Nếu bạn có bất kỳ thắc mắc nào, vui lòng liên hệ với quản lý.</p>
            <p>Trân trọng,<br>Hệ thống quản lý rạp chiếu phim</p>
        `
    }

    try {
        console.log('🔄 Gửi email thông báo nhân viên mới...')

        // Thử gọi API gửi email với authentication
        const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
        const token = userInfo.token

        console.log('🔑 Auth token for email:', token ? 'Có token' : 'Không có token')

        // Chỉ dùng 1 endpoint chính xác
        const emailEndpoint = 'http://localhost:8080/api/email/send-employee-notification'

        console.log('📧 Endpoint email:', emailEndpoint)
        console.log('📧 Dữ liệu email:', { email, employeeId, fullName })

        // Gọi API gửi email với RequestParam
        response = await axios.post(emailEndpoint, null, {
            params: {
                email: email,
                tenNhanVien: fullName,
                idNhanVien: employeeId,
                chucVu: 'THU_NGAN'
            },
            headers: {
                'Authorization': `Bearer ${token}`
            }
        })

        console.log('✅ Email đã được gửi thành công!', response.data)
        return true

    } catch (error) {
        console.warn('⚠️ Không thể gửi email thực tế:', error)

        // Fallback: hiển thị thông tin trong console để admin có thể gửi thủ công
        console.log(`
        📧 THÔNG TIN EMAIL CẦN GỬI THỦ CÔNG:
        ======================================
        To: ${email}
        Subject: ID Đăng ký tài khoản nhân viên - Cinema System
        
        Nội dung:
        Chào mừng bạn đến với hệ thống quản lý rạp chiếu phim!
        
        Xin chào ${fullName},
        
        Bạn đã được thêm vào hệ thống với vai trò nhân viên. 
        Để hoàn tất việc đăng ký tài khoản, vui lòng sử dụng ID nhân viên sau:
        
        ID Nhân viên: ${employeeId}
        
        Hướng dẫn đăng ký:
        1. Truy cập trang đăng ký nhân viên
        2. Nhập ID nhân viên: ${employeeId}
        3. Điền thông tin tài khoản (tên đăng nhập, mật khẩu)
        4. Hoàn tất đăng ký và đăng nhập
        
        Nếu bạn có bất kỳ thắc mắc nào, vui lòng liên hệ với quản lý.
        
        Trân trọng,
        Hệ thống quản lý rạp chiếu phim
        ======================================
        `)

        return false
    }
}

// Function để lấy tên nhân viên với fallback
function getEmployeeName(employee) {
    return employee.hoTen || employee.tenNhanVien || employee.fullName || employee.tenDangNhap || 'N/A'
}

// Reset mật khẩu cho nhân viên
async function resetPassword(employee) {
    const employeeName = getEmployeeName(employee)
    const confirmed = confirm(`🔑 Bạn có chắc chắn muốn reset mật khẩu cho nhân viên "${employeeName}"?\n\nMật khẩu mới sẽ được gửi qua email.`)

    if (!confirmed) return

    try {
        console.log(`🔑 Reset mật khẩu cho nhân viên:`, employee)
        console.log(`🔑 Employee tenDangNhap:`, employee.tenDangNhap)
        console.log(`🔑 Employee email:`, employee.email)

        // Chuẩn bị dữ liệu: ưu tiên email/hoTen, fallback username
        const username = employee.tenDangNhap || employee.username || employee.userName
        const hoTen = getEmployeeName(employee)
        const email = employee.email

        console.log('🔍 Debug employee fields:')
        console.log('   - employee.tenDangNhap:', employee.tenDangNhap)
        console.log('   - employee.username:', employee.username)
        console.log('   - employee.userName:', employee.userName)
        console.log('   - employee.hoTen:', employee.hoTen)
        console.log('   - getEmployeeName(employee):', hoTen)
        console.log('   - employee.email:', email)
        console.log('   - Final username:', username)

        // Lấy token từ localStorage
        const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
        const token = userInfo.token

        if (!token) {
            alert('❌ Bạn chưa đăng nhập! Vui lòng đăng nhập lại.')
            return
        }

        // Chuẩn bị danh sách endpoint để thử theo đúng ưu tiên
        const attempts = []
        const emailOrName = (email && email.includes('@')) ? email : (hoTen || '')
        if (emailOrName) {
            attempts.push({
                kind: 'emailOrName',
                url: `http://localhost:8080/api/user/reset-password-by-email-or-name?emailOrName=${encodeURIComponent(emailOrName)}`
            })
        }
        if (username) {
            attempts.push({
                kind: 'username',
                url: `http://localhost:8080/api/user/${encodeURIComponent(username)}/reset-password`
            })
        }

        if (attempts.length === 0) {
            alert('❌ Không có email/họ tên hoặc username! Không thể reset mật khẩu.')
            return
        }

        console.log('🔄 Reset password attempts (in order):', attempts)

        let response = null
        let tried = []
        let lastError = null
        for (const attempt of attempts) {
            try {
                console.log(`🔗 Trying endpoint [${attempt.kind}]:`, attempt.url)
                response = await axios.post(attempt.url, {}, {
                    headers: {
                        'Authorization': `Bearer ${token}`,
                        'Content-Type': 'application/json'
                    }
                })
                console.log(`✅ Success with [${attempt.kind}]`, response.data)
                break
            } catch (e) {
                const status = e.response?.status
                const data = e.response?.data
                console.warn(`❌ Failed [${attempt.kind}] ${status} at ${attempt.url}`, data)
                tried.push({ kind: attempt.kind, url: attempt.url, status })
                lastError = e
            }
        }

        if (!response) {
            console.error('❌ All reset endpoints failed:', tried)
            let detail = tried.map(t => `${t.kind}:${t.status || 'no-response'}`).join(', ')
            throw Object.assign(new Error('All reset endpoints failed'), { tried })
        }

        // Thành công
        console.log('✅ Reset mật khẩu thành công:', response.data)

        // Hiển thị thông báo thành công
        alert(`✅ Reset mật khẩu thành công!\n\nNhân viên "${employeeName}" sẽ nhận được mật khẩu mới qua email.\n\nMật khẩu mới: ${response.data.newPassword || 'Đã gửi qua email'}`)

        return

    } catch (error) {
        console.error('❌ Lỗi khi reset mật khẩu:', error)
        console.error('❌ Error response:', error.response)
        console.error('❌ Error status:', error.response?.status)
        console.error('❌ Error data:', error.response?.data)

        // Hiển thị lỗi cụ thể
        let errorMessage = '❌ Lỗi khi reset mật khẩu!'
        if (error.response?.status === 404) {
            errorMessage = '❌ Không tìm thấy nhân viên với thông tin này!'
        } else if (error.response?.status === 403) {
            errorMessage = '❌ Không có quyền reset mật khẩu!'
        } else if (error.response?.status === 500) {
            errorMessage = '❌ Lỗi server! Backend có thể chưa implement endpoint reset password tương ứng (username hoặc emailOrName).'
        } else if (error.response?.data?.message) {
            errorMessage = `❌ ${error.response.data.message}`
        }

        alert(errorMessage)
    }
}

function editEmployee(employee) {
    // Set employee data for editing
    editingEmployee.value = { ...employee }
    originalEmployee.value = { ...employee }
    showEditModal.value = true
}

// Functions to manage employees list
function addNewEmployee(newEmployee) {
    // Thêm item mới lên đầu danh sách
    employees.value.unshift(newEmployee)
    console.log('✅ New employee added to top:', newEmployee)
}

function updateEmployeeInList(updatedEmployee) {
    const index = employees.value.findIndex(emp => emp.id === updatedEmployee.id)
    if (index !== -1) {
        employees.value[index] = updatedEmployee
        console.log('✅ Employee updated:', updatedEmployee)
    }
}

function removeEmployee(employeeId) {
    employees.value = employees.value.filter(emp => emp.id !== employeeId)
    console.log('✅ Employee removed:', employeeId)
}

function closeEditModal() {
    showEditModal.value = false
    editingEmployee.value = {}
}

async function submitEditEmployee() {
    if (isSubmitting.value) return

    // Định nghĩa updateData ở ngoài try-catch để có thể sử dụng trong catch
    let updateData = {}

    try {
        isSubmitting.value = true
        console.log('📝 Cập nhật nhân viên:', editingEmployee.value)

        // Validate required fields theo StaffUpdateDto (không bắt buộc email)
        if (!editingEmployee.value.hoTen || !editingEmployee.value.soDienThoai) {
            alert('❌ Vui lòng điền đầy đủ thông tin bắt buộc: Tên nhân viên, Số điện thoại!')
            return
        }

        // Validate email format (chỉ khi có email nhập vào)
        if (editingEmployee.value.email) {
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
            if (!emailRegex.test(editingEmployee.value.email)) {
                alert('❌ Email không hợp lệ!')
                return
            }
        }

        // Validate phone format (0xxxxxxxxx)
        const phoneRegex = /^0\d{9,10}$/
        if (!phoneRegex.test(editingEmployee.value.soDienThoai)) {
            alert('❌ Số điện thoại không hợp lệ! (Phải bắt đầu bằng 0 và có 10-11 số)')
            return
        }

        // Validate gender format
        if (editingEmployee.value.gioiTinh && !['Nam', 'Nu', 'Khac'].includes(editingEmployee.value.gioiTinh)) {
            alert('❌ Giới tính phải là Nam, Nu hoặc Khac!')
            return
        }

        // Validate employee ID
        if (!editingEmployee.value.id) {
            alert('❌ Không tìm thấy ID nhân viên!')
            return
        }

        // Validation ngày tháng
        if (editingEmployee.value.ngaySinh && editingEmployee.value.ngaySinh !== 'N/A') {
            const ngaySinhDate = new Date(editingEmployee.value.ngaySinh)
            if (isNaN(ngaySinhDate.getTime())) {
                alert('❌ Ngày sinh không hợp lệ!')
                return
            }
        }

        if (editingEmployee.value.ngayVaoLam && editingEmployee.value.ngayVaoLam !== 'N/A') {
            const ngayVaoLamDate = new Date(editingEmployee.value.ngayVaoLam)
            if (isNaN(ngayVaoLamDate.getTime())) {
                alert('❌ Ngày vào làm không hợp lệ!')
                return
            }
        }

        // Helper function để format ngày tháng
        const formatDate = (dateString) => {
            if (!dateString || dateString === 'N/A') return null
            const date = new Date(dateString)
            if (isNaN(date.getTime())) return null
            return date.toISOString().split('T')[0] // Format: yyyy-MM-dd
        }

        // Helper function để format số nguyên
        const formatInteger = (value) => {
            if (!value || value === 'N/A' || value === '') return null
            const num = parseInt(value)
            return isNaN(num) ? null : num
        }

        // Chuẩn bị email: chỉ gửi khi thực sự đổi và khác với email cũ (đã trim)
        const oldEmail = (originalEmployee.value.email || '').trim()
        const newEmailTrimmed = (editingEmployee.value.email || '').trim()
        const shouldSendEmail = newEmailTrimmed && newEmailTrimmed !== oldEmail

        // Payload cho endpoint PUT /api/user/update-staff
        const updateData = {
            id: editingEmployee.value.id, // Thêm ID vào payload
            tenNhanVien: editingEmployee.value.hoTen,
            soDienThoai: editingEmployee.value.soDienThoai,
            ngaySinh: formatDate(editingEmployee.value.ngaySinh),
            gioiTinh: editingEmployee.value.gioiTinh,
            cccd: formatInteger(editingEmployee.value.cccd),
            ngayVaoLam: formatDate(editingEmployee.value.ngayVaoLam),
            idRapChieu: formatInteger(editingEmployee.value.idRapChieu),
            // Thêm các field có thể cần thiết
            chucVu: editingEmployee.value.chucVu || 'THU_NGAN', // Chức vụ mặc định
            vaiTro: editingEmployee.value.vaiTro || 'EMPLOYEE' // Vai trò mặc định
        }

        if (shouldSendEmail) {
            updateData.email = newEmailTrimmed
        }

        // KHÔNG gửi email trong payload để tránh validation error
        console.log('📧 Không gửi email trong payload để tránh validation error')
        console.log('📧 Email hiện tại:', editingEmployee.value.email)

        console.log('📝 Dữ liệu cập nhật (StaffUpdateDto):', updateData)
        console.log('📝 updateData type:', typeof updateData)
        console.log('📝 updateData is null?', updateData === null)
        console.log('📝 updateData is empty?', Object.keys(updateData).length === 0)
        console.log('📝 Employee ID:', editingEmployee.value.id)
        console.log('📝 Employee tên đăng nhập:', editingEmployee.value.tenDangNhap)
        console.log('📝 Employee email:', editingEmployee.value.email)
        console.log('📝 Payload có ID:', updateData.id ? 'CÓ' : 'KHÔNG')
        console.log('📝 Payload có tenNhanVien:', updateData.tenNhanVien ? 'CÓ' : 'KHÔNG')
        console.log('📝 Ngày sinh gốc:', editingEmployee.value.ngaySinh)
        console.log('📝 Ngày sinh sau xử lý:', updateData.ngaySinh)
        console.log('📝 Ngày vào làm gốc:', editingEmployee.value.ngayVaoLam)
        console.log('📝 Ngày vào làm sau xử lý:', updateData.ngayVaoLam)
        console.log('📝 Payload có tenNhanVien:', updateData.tenNhanVien ? 'CÓ' : 'KHÔNG')
        console.log('📝 Email cũ:', oldEmail)
        console.log('📝 Email mới (trim):', newEmailTrimmed)
        console.log('📝 Gửi email trong payload?', shouldSendEmail ? 'CÓ' : 'KHÔNG')
        console.log('📝 Payload có soDienThoai:', updateData.soDienThoai ? 'CÓ' : 'KHÔNG')
        console.log('📝 Payload có idRapChieu:', updateData.idRapChieu ? 'CÓ' : 'KHÔNG')
        console.log('📝 Full payload JSON:', JSON.stringify(updateData, null, 2))
        console.log('📝 API URL:', `http://localhost:8080/api/employees/${editingEmployee.value.id}`)
        console.log('📝 Request payload chi tiết:')
        console.log('   - tenNhanVien:', updateData.tenNhanVien)
        console.log('   - email:', updateData.email)
        console.log('   - soDienThoai:', updateData.soDienThoai)
        console.log('   - ngaySinh:', updateData.ngaySinh)
        console.log('   - gioiTinh:', updateData.gioiTinh)
        console.log('   - cccd:', updateData.cccd)
        console.log('   - ngayVaoLam:', updateData.ngayVaoLam)
        console.log('   - idRapChieu:', updateData.idRapChieu)

        // Get auth token
        const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
        const token = userInfo.token
        console.log('📝 Auth token:', token ? 'Có token' : 'Không có token')

        if (!token) {
            alert('❌ Bạn chưa đăng nhập! Vui lòng đăng nhập lại.')
            return
        }

        // Bỏ qua test endpoint để tránh lỗi đỏ trong console

        // Call API to update employee - chỉ sử dụng endpoint chính
        console.log('🔄 Gọi API /api/employees/{id}...')
        console.log('🔄 Full request details:')
        console.log('   - URL:', `http://localhost:8080/api/employees/${editingEmployee.value.id}`)
        console.log('   - Method: PUT')
        console.log('   - Headers:', {
            'Authorization': `Bearer ${token?.substring(0, 20)}...`,
            'Content-Type': 'application/json'
        })
        console.log('   - Payload:', JSON.stringify(updateData, null, 2))

        // Chỉ sử dụng endpoint chính: PUT /api/user/update-staff
        console.log('🔄 Gọi API PUT /api/user/update-staff...')
        console.log('📝 Payload gửi đi:', JSON.stringify(updateData, null, 2))
        console.log('📝 Payload có email không?', updateData.hasOwnProperty('email') ? 'CÓ' : 'KHÔNG')
        console.log('📝 Payload keys:', Object.keys(updateData))

        const response = await axios.put('http://localhost:8080/api/user/update-staff', updateData, {
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json'
            }
        })

        console.log('✅ Update thành công với PUT /api/user/update-staff')
        console.log('📊 Response data:', response.data)

        console.log(`✅ Update thành công`)

        console.log('✅ Cập nhật nhân viên thành công:', response.data)

        // Update local data
        console.log('🔍 Tìm kiếm employee với ID:', editingEmployee.value.id)
        console.log('🔍 Danh sách employees hiện tại:', employees.value.map(emp => ({ id: emp.id, tenDangNhap: emp.tenDangNhap, email: emp.email })))

        // Không cần cập nhật local data vì sẽ reload từ API
        console.log('✅ Sẽ reload dữ liệu từ API để đảm bảo tính chính xác')

        // Lưu tên nhân viên trước khi reset
        console.log('🔍 Debug tên nhân viên:')
        console.log('   - updateData.tenNhanVien:', updateData.tenNhanVien)
        console.log('   - editingEmployee.value.hoTen:', editingEmployee.value.hoTen)
        console.log('   - editingEmployee.value.tenNhanVien:', editingEmployee.value.tenNhanVien)
        console.log('   - editingEmployee.value.fullName:', editingEmployee.value.fullName)
        console.log('   - editingEmployee.value.tenDangNhap:', editingEmployee.value.tenDangNhap)
        console.log('   - editingEmployee.value (full object):', editingEmployee.value)

        const employeeName = updateData.tenNhanVien ||
            editingEmployee.value.tenNhanVien ||
            editingEmployee.value.hoTen ||
            editingEmployee.value.tenDangNhap ||
            'nhân viên'
        console.log('   - employeeName cuối cùng:', employeeName)

        // Đóng modal và reset form
        showEditModal.value = false
        editingEmployee.value = {}
        isSubmitting.value = false

        // Reload dữ liệu từ API để đảm bảo dữ liệu mới nhất
        await loadEmployees()

        // Hiển thị thông báo với tên nhân viên
        alert(`✅ Cập nhật nhân viên "${employeeName}" thành công!`)

    } catch (error) {
        console.error('❌ Lỗi khi cập nhật nhân viên:', error)
        console.error('❌ Error response:', error.response)
        console.error('❌ Error status:', error.response?.status)
        console.error('❌ Error data:', error.response?.data)
        console.error('❌ Request payload was:', JSON.stringify(updateData, null, 2))

        // Reset trạng thái loading
        isSubmitting.value = false

        // Xử lý lỗi cụ thể
        if (error.response?.status === 500) {
            const errorMessage = error.response?.data?.message || 'Lỗi server 500'
            console.error('❌ Server error 500:', errorMessage)
            alert(`❌ Lỗi server: ${errorMessage}\n\n🔍 Có thể do:\n1. Backend chưa implement endpoint\n2. Payload không đúng format\n3. Database connection issue`)
            return
        }

        // Xử lý lỗi email trùng
        if (error.response?.status === 400 || error.response?.status === 409) {
            const errorMessage = error.response?.data?.message || error.response?.data?.error || 'Email đã được sử dụng bởi tài khoản khác'
            console.error('❌ Email validation error:', errorMessage)
            console.error('❌ Backend response data:', error.response?.data)

            if (errorMessage.includes('email') || errorMessage.includes('Email')) {
                alert(`❌ Lỗi: ${errorMessage}\n\n💡 Gợi ý: Khi chỉnh sửa nhân viên, email có thể giữ nguyên hoặc thay đổi thành email khác chưa được sử dụng.`)
                return
            }
        }

        // Chi tiết lỗi từ backend
        if (error.response) {
            console.error('❌ Backend response data:', error.response.data)
            console.error('❌ Backend response status:', error.response.status)
            console.error('❌ Backend response statusText:', error.response.statusText)
            console.error('❌ Backend response headers:', error.response.headers)
            console.error('❌ Backend response config:', error.response.config)

            // Debug chi tiết response data
            if (error.response.data) {
                console.error('📝 Chi tiết error data:')
                console.error('   - Type:', typeof error.response.data)
                console.error('   - Content:', error.response.data)
                if (typeof error.response.data === 'object') {
                    console.error('   - Keys:', Object.keys(error.response.data))
                    if (error.response.data.message) {
                        console.error('   - Message:', error.response.data.message)
                    }
                    if (error.response.data.error) {
                        console.error('   - Error:', error.response.data.error)
                    }
                    if (error.response.data.details) {
                        console.error('   - Details:', error.response.data.details)
                    }
                    if (error.response.data.timestamp) {
                        console.error('   - Timestamp:', error.response.data.timestamp)
                    }
                    if (error.response.data.path) {
                        console.error('   - Path:', error.response.data.path)
                    }
                }
            }

            // Hiển thị lỗi cụ thể cho user
            let errorMessage = 'Có lỗi xảy ra khi cập nhật nhân viên'

            if (error.response.status === 400) {
                errorMessage = error.response.data?.message || 'Dữ liệu không hợp lệ'
            } else if (error.response.status === 409) {
                errorMessage = 'Email đã được sử dụng bởi nhân viên khác'
            } else if (error.response.status === 404) {
                errorMessage = 'Không tìm thấy nhân viên'
            } else if (error.response.status === 403) {
                errorMessage = 'Không có quyền cập nhật nhân viên'
            } else if (error.response.status === 500) {
                errorMessage = `Lỗi server: ${error.response.data?.message || 'Vui lòng thử lại sau'}`
            }

            alert(`❌ ${errorMessage}`)
        } else if (error.request) {
            console.error('❌ Network error:', error.request)
            console.error('❌ Request details:', {
                url: error.config?.url,
                method: error.config?.method,
                headers: error.config?.headers
            })
            alert('❌ Lỗi kết nối mạng. Vui lòng kiểm tra kết nối.')
        } else {
            console.error('❌ Error:', error.message)
            console.error('❌ Error stack:', error.stack)
            alert(`❌ Lỗi: ${error.message}`)
        }

        return
    }

    // Update local data after successful API call
    const index = employees.value.findIndex(emp => emp.id === editingEmployee.value.id)
    console.log('🔍 Index tìm thấy:', index)

    if (index !== -1) {
        console.log('🔍 Dữ liệu cũ:', employees.value[index])
        employees.value[index] = { ...employees.value[index], ...updateData }
        console.log('✅ Updated employee at index:', index, 'New data:', employees.value[index])
    } else {
        console.log('⚠️ Employee not found in local data, reloading from API...')
        // Reload data from API if employee not found locally
        await loadEmployees()
    }

    alert(`✅ Cập nhật nhân viên "${editingEmployee.value.hoTen}" thành công!`)

    // Debug pagination sau khi cập nhật
    console.log('🔍 Pagination sau khi cập nhật:')
    console.log('   - Current page:', currentPage.value)
    console.log('   - Total pages:', totalPages.value)
    console.log('   - Paginated employees:', paginatedEmployees.value.map(emp => ({ id: emp.id, tenDangNhap: emp.tenDangNhap, email: emp.email })))

    closeEditModal()
}


async function loadEmployees() {
    try {
        console.log('🔄 Loading employees from API: /api/employees')

        // Test API endpoint trước
        console.log('🔍 Testing /api/employees endpoint...')
        const response = await fetchCustomers()
        console.log('📡 Raw API response:', response)
        console.log('📡 Response status:', response?.status)
        console.log('📡 Response headers:', response?.headers)

        const raw = response?.data
        console.log('📡 Response data:', raw)
        console.log('📡 Response data type:', typeof raw)
        console.log('📡 Response data is array:', Array.isArray(raw))

        const rawEmployees = Array.isArray(raw) ? raw : (raw?.data || [])
        console.log('📡 Raw employees array:', rawEmployees)
        console.log('📡 Raw employees length:', rawEmployees.length)
        console.log('📡 API endpoint used: /api/employees')
        console.log('📡 Full response structure:', {
            status: response?.status,
            data: response?.data,
            isArray: Array.isArray(response?.data),
            dataType: typeof response?.data
        })

        // Debug: Log first employee raw data structure
        if (rawEmployees.length > 0) {
            console.log('🔍 FIRST EMPLOYEE RAW DATA:')
            console.log('   - Full object:', rawEmployees[0])
            console.log('   - Keys:', Object.keys(rawEmployees[0]))
            console.log('   - Values:', Object.values(rawEmployees[0]))

            // Log each field individually
            const firstEmp = rawEmployees[0]
            console.log('🔍 FIELD MAPPING CHECK:')
            console.log('   - id:', firstEmp.id)
            console.log('   - tenDangNhap:', firstEmp.tenDangNhap)
            console.log('   - hoTen:', firstEmp.hoTen)
            console.log('   - fullName:', firstEmp.fullName)
            console.log('   - tenNhanVien:', firstEmp.tenNhanVien)
            console.log('   - email:', firstEmp.email)
            console.log('   - soDienThoai:', firstEmp.soDienThoai)
            console.log('   - phone:', firstEmp.phone)
            console.log('   - gioiTinh:', firstEmp.gioiTinh)
            console.log('   - gender:', firstEmp.gender)
            console.log('   - ngaySinh:', firstEmp.ngaySinh)
            console.log('   - birthDate:', firstEmp.birthDate)
            console.log('   - cccd:', firstEmp.cccd)
            console.log('   - cmnd:', firstEmp.cmnd)
            console.log('   - ngayVaoLam:', firstEmp.ngayVaoLam)
            console.log('   - startDate:', firstEmp.startDate)
            console.log('   - idRapChieu:', firstEmp.idRapChieu)
            console.log('   - cinemaId:', firstEmp.cinemaId)
            console.log('   - vaiTro:', firstEmp.vaiTro)
            console.log('   - role:', firstEmp.role)
            console.log('   - trangThai:', firstEmp.trangThai)
            console.log('   - status:', firstEmp.status)
        }

        // Normalize dữ liệu từ backend và sắp xếp theo ID giảm dần
        const normalizedEmployees = rawEmployees.map(emp => normalizeEmployeeData(emp))
        employees.value = normalizedEmployees.sort((a, b) => (b.id || 0) - (a.id || 0))

        console.log('✅ Normalized employees:', employees.value.length)
        if (employees.value.length > 0) {
            console.log('✅ First normalized employee:', employees.value[0])
        }

        // Kiểm tra dữ liệu đã load
        if (employees.value.length > 0) {
            console.log('✅ Dữ liệu từ API có sẵn')
            console.log('📊 Kiểm tra dữ liệu thực tế từ API:')
            console.log('   - Số lượng nhân viên:', employees.value.length)
            console.log('   - Ví dụ nhân viên đầu tiên:', employees.value[0])
            console.log('   - Keys có sẵn:', Object.keys(employees.value[0]))

            // Kiểm tra các field quan trọng
            const firstEmp = employees.value[0]
            console.log('📊 Field mapping check:')
            console.log('   - hoTen:', firstEmp.hoTen)
            console.log('   - fullName:', firstEmp.fullName)
            console.log('   - tenNhanVien:', firstEmp.tenNhanVien)
            console.log('   - soDienThoai:', firstEmp.soDienThoai)
            console.log('   - phone:', firstEmp.phone)
            console.log('   - gioiTinh:', firstEmp.gioiTinh)
            console.log('   - gender:', firstEmp.gender)
            console.log('   - ngaySinh:', firstEmp.ngaySinh)
            console.log('   - birthDate:', firstEmp.birthDate)
            console.log('   - cccd:', firstEmp.cccd)
            console.log('   - cmnd:', firstEmp.cmnd)
            console.log('   - ngayVaoLam:', firstEmp.ngayVaoLam)
            console.log('   - startDate:', firstEmp.startDate)
            console.log('   - vaiTro:', firstEmp.vaiTro)
            console.log('   - role:', firstEmp.role)
            console.log('   - idVaiTro:', firstEmp.idVaiTro)
            console.log('   - id_vai_tro:', firstEmp.id_vai_tro)
            console.log('   - chucVu:', firstEmp.chucVu)
            console.log('   - chuc_vu:', firstEmp.chuc_vu)
        } else {
            console.log('⚠️ Không có dữ liệu nhân viên từ API')
        }
    } catch (error) {
        console.error('❌ Lỗi khi tải dữ liệu nhân viên:', error)
        console.error('❌ Error details:', {
            message: error.message,
            status: error.response?.status,
            statusText: error.response?.statusText,
            data: error.response?.data,
            config: error.config
        })

        // Fallback: thử endpoint khác
        console.log('🔄 Thử endpoint khác...')
        try {
            const fallbackResponse = await axios.get('http://localhost:8080/api/employees', {
                headers: {
                    'Authorization': `Bearer ${JSON.parse(localStorage.getItem('userInfo') || '{}').token}`,
                    'Content-Type': 'application/json'
                }
            })
            console.log('✅ Fallback endpoint thành công:', fallbackResponse)
            const raw = fallbackResponse?.data
            const rawEmployees = Array.isArray(raw) ? raw : (raw?.data || [])
            employees.value = rawEmployees.map(emp => normalizeEmployeeData(emp))
        } catch (fallbackError) {
            console.error('❌ Fallback endpoint cũng thất bại:', fallbackError)
            employees.value = []
        }
    }
}

async function loadBranches() {
    try {
        const response = await fetchBranches()
        const raw = response?.data
        const rawBranches = Array.isArray(raw) ? raw : (raw?.data || [])

        branches.value = rawBranches
        console.log('✅ Loaded branches:', branches.value)
    } catch (error) {
        console.error('❌ Lỗi khi tải dữ liệu rạp chiếu:', error)
        branches.value = []
    }
}

// Normalize dữ liệu từ backend để hiển thị đúng
function normalizeEmployeeData(emp) {
    console.log('🔍 Normalizing employee data:', emp)

    const normalized = {
        id: emp.id || emp.idUser || emp.idNhanVien,
        tenDangNhap: emp.tenDangNhap || emp.username || emp.userName,
        // Mapping cho hoTen - ưu tiên các field có thể có từ BE
        hoTen: emp.hoTen || emp.fullName || emp.tenNhanVien || emp.tenKhachHang || emp.name || emp.ten || emp.hoTenNhanVien || emp.tenDangNhap || 'N/A',
        email: emp.email || 'N/A',
        // Mapping cho số điện thoại - ưu tiên các field có thể có từ BE
        soDienThoai: (emp.so_dien_thoai ?? emp.soDienThoai ?? emp.phone ?? emp.sdt ?? emp.soDienThoaiNhanVien ?? emp.dienThoai ?? '').toString().trim() || 'N/A',
        // Mapping cho giới tính - ưu tiên các field có thể có từ BE
        gioiTinh: emp.gioiTinh || emp.gioi_tinh || emp.gender || emp.gioiTinhNhanVien || 'N/A',
        // Mapping cho ngày sinh - ưu tiên các field có thể có từ BE
        ngaySinh: emp.ngaySinh || emp.ngay_sinh || emp.birthDate || emp.ngaySinhNhanVien || emp.ngaySinhUser || 'N/A',
        // Mapping cho CCCD - ưu tiên các field có thể có từ BE
        cccd: emp.cccd || emp.cmnd || emp.cccdNhanVien || emp.soCCCD || 'N/A',
        // Mapping cho ngày vào làm - ưu tiên các field có thể có từ BE
        ngayVaoLam: emp.ngayVaoLam || emp.startDate || emp.ngayVaoLamNhanVien || emp.ngayBatDau || 'N/A',
        // Mapping cho rạp chiếu - ưu tiên các field có thể có từ BE
        idRapChieu: emp.idRapChieu || emp.cinemaId || emp.idChiNhanh || emp.rapChieuId || 'N/A',
        // Thông tin dành cho khách hàng
        hangThanhVien: emp.hang_thanh_vien || emp.hangThanhVien || emp.hang || 'N/A',
        diemTichLuy: emp.diem_tich_luy ?? emp.diemTichLuy ?? 0,
        soLanMuaVe: emp.so_lan_mua_ve ?? emp.soLanMuaVe ?? 0,
        tongTienDaMua: emp.tong_tien_da_mua ?? emp.tongTienDaMua ?? 0,
        vaiTro: emp.idVaiTro || emp.id_vai_tro || emp.vaiTro || emp.role || null,
        chucVu: emp.chucVu || emp.chuc_vu || emp.position || null,
        trangThai: emp.trangThai || emp.status || emp.trangThaiHoatDong || 'N/A',
        ngayTao: emp.ngayTao || emp.createdAt || 'N/A',
        // Giữ nguyên tất cả dữ liệu gốc để debug
        ...emp
    }

    console.log('🔍 Normalized result:', normalized)
    console.log('🔍 hoTen value:', normalized.hoTen)
    console.log('🔍 soDienThoai value:', normalized.soDienThoai)
    console.log('🔍 gioiTinh value:', normalized.gioiTinh)
    console.log('🔍 ngaySinh value:', normalized.ngaySinh)
    console.log('🔍 cccd value:', normalized.cccd)
    console.log('🔍 ngayVaoLam value:', normalized.ngayVaoLam)
    console.log('🔍 idRapChieu value:', normalized.idRapChieu)
    console.log('🔍 vaiTro value:', normalized.vaiTro)
    console.log('🔍 vaiTro type:', typeof normalized.vaiTro)
    console.log('🔍 chucVu value:', normalized.chucVu)
    console.log('🔍 chucVu type:', typeof normalized.chucVu)

    return normalized
}

// Định dạng tiền tệ VND an toàn
function formatCurrency(value) {
    const num = Number(value)
    if (!isFinite(num)) return '0 ₫'
    try {
        return num.toLocaleString('vi-VN') + ' ₫'
    } catch (e) {
        return `${num} ₫`
    }
}

onMounted(() => {
    console.log('🚀 EmployeeManagement onMounted called!')
    console.log('🚀 Starting to load employees...')

    loadEmployees()
    loadBranches()

    // Test các endpoint reset password có sẵn
    // Bỏ qua test endpoints để tránh lỗi đỏ trong console
})

// Test các endpoint email có sẵn
async function testEmailEndpoints() {
    const token = JSON.parse(localStorage.getItem('userInfo') || '{}').token
    if (!token) {
        console.log('❌ Không có token để test email endpoints')
        return
    }

    const emailEndpoints = [
        '/api/email/send-employee-registration',
        '/api/email/send',
        '/api/admin/email/send-employee-registration',
        '/api/notification/send-email',
        '/api/email',
        '/api/mail/send'
    ]

    console.log('🔍 Testing email endpoints...')

    for (const endpoint of emailEndpoints) {
        try {
            const response = await axios.options(`http://localhost:8080${endpoint}`, {
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json'
                }
            })
            console.log(`✅ ${endpoint} - Available (${response.status})`)
        } catch (error) {
            console.log(`❌ ${endpoint} - Not available (${error.response?.status || 'No response'})`)
        }
    }
}

// Test các endpoint update có sẵn
async function testUpdateEndpoints() {
    const token = JSON.parse(localStorage.getItem('userInfo') || '{}').token
    if (!token) {
        console.log('❌ Không có token để test update endpoints')
        return
    }

    const updateEndpoints = [
        '/api/user/update-staff',
        '/api/update-staff',
        '/api/admin/employees/update',
        '/api/employees/update',
        '/api/user/update',
        '/api/admin/update-staff',
        '/api/staff/update'
    ]

    console.log('🔍 Testing update endpoints...')

    for (const endpoint of updateEndpoints) {
        try {
            // Test với OPTIONS request
            const response = await axios.options(`http://localhost:8080${endpoint}`, {
                headers: {
                    'Authorization': `Bearer ${token}`,
                    'Content-Type': 'application/json'
                }
            })
            console.log(`✅ ${endpoint} - Available (${response.status})`)
        } catch (error) {
            console.log(`❌ ${endpoint} - Not available (${error.response?.status || 'No response'})`)
            if (error.response?.data) {
                console.log(`   - Error details:`, error.response.data)
            }
        }
    }
}
</script>

<style scoped>
.employee-page {
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
    min-height: 100vh;
    padding: 32px;
}

.page-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    background: #fff;
    padding: 24px 32px;
    border-radius: 16px;
    margin-bottom: 24px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.header-content h1 {
    margin: 0;
    color: #2c3e50;
    font-size: 28px;
    font-weight: 700;
}

.page-subtitle {
    color: #7f8c8d;
    margin: 8px 0 0;
    font-size: 16px;
}

.header-actions {
    display: flex;
    gap: 12px;
}

.btn {
    padding: 12px 20px;
    border: none;
    border-radius: 8px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    gap: 8px;
}

.btn-primary {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
    box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
}

.btn-secondary {
    background: linear-gradient(135deg, #6c757d 0%, #495057 100%);
    color: white;
    box-shadow: 0 4px 15px rgba(108, 117, 125, 0.4);
}

.btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(0, 0, 0, 0.15);
}

.stats-section {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 20px;
    margin-bottom: 24px;
}

.stat-card {
    background: #fff;
    padding: 24px;
    border-radius: 16px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
    display: flex;
    align-items: center;
    gap: 16px;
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

.stat-number {
    font-size: 24px;
    font-weight: 700;
    color: #2c3e50;
}

.stat-label {
    color: #7f8c8d;
    font-size: 14px;
}

.filters-section {
    background: linear-gradient(135deg, #ffffff 0%, #f8fafc 100%);
    padding: 24px;
    border-radius: 16px;
    margin-bottom: 24px;
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
    border: 1px solid #e2e8f0;
}

.filters-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    padding-bottom: 16px;
    border-bottom: 2px solid #f1f5f9;
}

.filters-title {
    margin: 0;
    color: #1e293b;
    font-size: 18px;
    font-weight: 700;
    display: flex;
    align-items: center;
    gap: 8px;
}

.filters-icon {
    font-size: 20px;
}

.filters-grid {
    display: grid;
    grid-template-columns: 2fr 1fr 1fr;
    gap: 20px;
    align-items: end;
}

.filter-group {
    display: flex;
    flex-direction: column;
    gap: 8px;
}

.filter-label {
    font-weight: 600;
    color: #374151;
    font-size: 14px;
    display: flex;
    align-items: center;
    gap: 6px;
    margin-bottom: 4px;
}

.filter-icon {
    font-size: 16px;
    opacity: 0.7;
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
    transition: all 0.3s ease;
    background: #ffffff;
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
    color: #000000;
}

.filter-input:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    transform: translateY(-1px);
}

.input-icon {
    position: absolute;
    left: 12px;
    top: 50%;
    transform: translateY(-50%);
    color: #9ca3af;
    font-size: 16px;
    pointer-events: none;
}

.select-wrapper {
    position: relative;
}

.filter-select {
    width: 100%;
    padding: 12px 40px 12px 16px;
    border: 2px solid #e2e8f0;
    border-radius: 12px;
    font-size: 14px;
    transition: all 0.3s ease;
    background: #ffffff;
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
    appearance: none;
    cursor: pointer;
    color: #000000;
}

.filter-select option {
    color: #000000;
    background: #ffffff;
    padding: 8px;
}

.filter-select:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    transform: translateY(-1px);
}

.select-arrow {
    position: absolute;
    right: 12px;
    top: 50%;
    transform: translateY(-50%);
    color: #6b7280;
    font-size: 12px;
    pointer-events: none;
    transition: transform 0.3s ease;
}

.filter-select:focus+.select-arrow {
    transform: translateY(-50%) rotate(180deg);
}

.btn-clear-filters {
    background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
    color: white;
    padding: 8px 16px;
    border: none;
    border-radius: 8px;
    font-size: 12px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    gap: 6px;
}

.btn-clear-filters:hover {
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(239, 68, 68, 0.3);
}

.table-container {
    background: #fff;
    border-radius: 16px;
    overflow: auto;
    /* Thay đổi từ hidden thành auto để có scroll */
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
    max-width: 100%;
}

table {
    width: 100%;
    border-collapse: collapse;
}

th,
td {
    padding: 16px;
    text-align: left;
    border-bottom: 1px solid #e2e8f0;
}

td:first-child {
    text-align: center;
    font-weight: 600;
    color: #374151;
    background: #f8fafc;
}

th {
    background: #f8f9fa;
    font-weight: 600;
    color: #2c3e50;
    white-space: nowrap;
    /* Ngăn text xuống dòng */
    min-width: 120px;
    /* Đặt chiều rộng tối thiểu */
}

.user-info {
    display: flex;
    align-items: center;
    gap: 12px;
    min-width: 200px;
    /* Đặt chiều rộng tối thiểu cho cột họ tên */
}

.user-details {
    flex: 1;
    min-width: 0;
    /* Cho phép text truncate */
}

.user-avatar {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-size: 18px;
}

.username {
    font-weight: 600;
    color: #2c3e50;
}

.created-date {
    font-size: 12px;
    color: #7f8c8d;
}

.role-badge,
.position-badge,
.status-badge {
    padding: 6px 12px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
    color: #fff !important;
}

.role-badge {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%) !important;
}

.position-badge {
    background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%) !important;
}

.status-badge {
    background: linear-gradient(135deg, #4CAF50 0%, #45a049 100%) !important;
}

.role-manager {
    background: #fef3c7;
    color: #d97706;
}

.role-employee {
    background: #dbeafe;
    color: #2563eb;
}

/* Position badge styles */
.position-cashier {
    background: #fef3c7;
    color: #d97706;
}

.position-support {
    background: #dbeafe;
    color: #2563eb;
}

.position-sales {
    background: #dcfce7;
    color: #16a34a;
}

.position-checker {
    background: #e0e7ff;
    color: #7c3aed;
}

.position-security {
    background: #fef2f2;
    color: #dc2626;
}

.position-cleaner {
    background: #f0fdf4;
    color: #15803d;
}

.position-manager {
    background: #fef3c7;
    color: #d97706;
}

.position-default {
    background: #f3f4f6;
    color: #6b7280;
}

.status-active {
    background: #d1fae5;
    color: #059669;
}

.status-inactive {
    background: #fee2e2;
    color: #dc2626;
}

.actions-cell {
    display: flex;
    gap: 8px;
}

.action-btn {
    width: 36px;
    height: 36px;
    border: none;
    border-radius: 8px;
    cursor: pointer;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 16px;
}

.edit.action-btn {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
}

.key.action-btn {
    background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
    color: white;
}

.action-btn:hover {
    transform: scale(1.1);
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
}

.pagination-section {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 24px;
    padding: 20px;
    background: #fff;
    border-radius: 16px;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.pagination-info {
    color: #000 !important;
    font-weight: 600;
}

.pagination-controls {
    display: flex;
    align-items: center;
    gap: 8px;
}

.pagination-btn,
.page-btn {
    padding: 8px 12px;
    border: 1px solid #e2e8f0;
    background: #fff;
    color: #000 !important;
    border-radius: 6px;
    cursor: pointer;
    transition: all 0.3s ease;
    font-weight: 600;
}

.page-btn.active {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    border-color: #667eea;
    color: white;
}

.loading-state {
    padding: 40px;
    text-align: center;
    color: #7f8c8d;
    font-size: 16px;
}

/* Modal Styles */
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
    animation: fadeIn 0.3s ease;
    user-select: none !important;
    /* Ngăn chặn select text khi click ra ngoài */
}

.modal-content {
    background: white;
    border-radius: 16px;
    width: 95%;
    /* Tăng từ 90% lên 95% */
    max-width: 700px;
    /* Tăng từ 500px lên 700px */
    max-height: 90vh;
    overflow-y: auto;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    animation: slideIn 0.3s ease;
    user-select: text !important;
    /* Cho phép select text trong modal */
}

.modal-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 20px 24px;
    border-bottom: 1px solid #e2e8f0;
}

.modal-header h3 {
    margin: 0;
    color: #2c3e50;
    font-size: 20px;
    font-weight: 700;
}

.modal-close {
    background: none;
    border: none;
    font-size: 24px;
    color: #7f8c8d;
    cursor: pointer;
    padding: 4px;
    border-radius: 4px;
    transition: all 0.3s ease;
}

.modal-close:hover {
    background: #f1f5f9;
    color: #374151;
}

.modal-body {
    padding: 24px;
}

.form-section {
    margin-bottom: 32px;
}

.section-title {
    margin: 0 0 16px 0;
    color: #2c3e50;
    font-size: 16px;
    font-weight: 700;
    padding: 12px 16px;
    background: linear-gradient(135deg, #f8fafc 0%, #e2e8f0 100%);
    border-radius: 8px;
    border-left: 4px solid #667eea;
}

.form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 16px;
    margin-bottom: 16px;
}

.form-group {
    margin-bottom: 0;
}

.info-box {
    display: flex;
    align-items: flex-start;
    gap: 12px;
    padding: 16px;
    background: linear-gradient(135deg, #e0f2fe 0%, #b3e5fc 100%);
    border: 1px solid #81d4fa;
    border-radius: 8px;
    margin-top: 20px;
}

.info-icon {
    font-size: 20px;
    flex-shrink: 0;
}

.info-text {
    color: #01579b;
    font-size: 14px;
    line-height: 1.5;
}

.form-group label {
    display: block;
    margin-bottom: 8px;
    font-weight: 600;
    color: #374151;
    font-size: 14px;
}

.form-group input,
.form-group select {
    width: 100%;
    padding: 12px 16px;
    border: 2px solid #e2e8f0;
    border-radius: 8px;
    font-size: 14px;
    font-weight: 600;
    /* Chữ đậm */
    color: #1a202c;
    /* Chữ đen */
    transition: all 0.3s ease;
    background: #ffffff;
}

.form-group input:focus,
.form-group select:focus {
    outline: none;
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
}

/* Placeholder text styling */
.form-group input::placeholder {
    color: #6b7280;
    font-weight: 500;
    opacity: 0.8;
}

/* Date input styling - text input với format YYYY-MM-DD */
.form-group input[pattern="[0-9]{4}-[0-9]{2}-[0-9]{2}"] {
    font-family: 'Courier New', monospace;
    letter-spacing: 1px;
    text-align: center;
    background: #ffffff;
    position: relative;
}

/* Thêm icon calendar cho date input */
.form-group input[pattern="[0-9]{4}-[0-9]{2}-[0-9]{2}"]::after {
    content: '📅';
    position: absolute;
    right: 12px;
    top: 50%;
    transform: translateY(-50%);
    pointer-events: none;
    font-size: 16px;
}

/* Focus state cho date input */
.form-group input[pattern="[0-9]{4}-[0-9]{2}-[0-9]{2}"]:focus {
    border-color: #667eea;
    box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    background: #f8fafc;
}

/* Ngăn chặn select text không mong muốn */

.modal-footer {
    display: flex;
    justify-content: flex-end;
    gap: 12px;
    padding: 20px 24px;
    border-top: 1px solid #e2e8f0;
    background: #f8fafc;
    border-radius: 0 0 16px 16px;
}

.loading-spinner {
    display: inline-block;
    width: 16px;
    height: 16px;
    border: 2px solid #ffffff;
    border-radius: 50%;
    border-top-color: transparent;
    animation: spin 1s ease-in-out infinite;
    margin-right: 8px;
}

@keyframes fadeIn {
    from {
        opacity: 0;
    }

    to {
        opacity: 1;
    }
}

@keyframes slideIn {
    from {
        opacity: 0;
        transform: translateY(-20px) scale(0.95);
    }

    to {
        opacity: 1;
        transform: translateY(0) scale(1);
    }
}

@keyframes spin {
    to {
        transform: rotate(360deg);
    }
}

/* Đổi màu chữ thành đen cho tất cả text trong bảng */
.table-container table {
    color: #000 !important;
}

.table-container th {
    color: #000 !important;
    font-weight: bold;
}

.table-container td {
    color: #000 !important;
}

.table-container .user-info .username {
    color: #000 !important;
}


/* Đổi màu chữ trong form */
.modal-content {
    color: #000 !important;
    user-select: text !important;
    -webkit-user-select: text !important;
    -moz-user-select: text !important;
    -ms-user-select: text !important;
}

.modal-content label {
    color: #000 !important;
    font-weight: 600;
    user-select: text !important;
}

.modal-content input,
.modal-content select {
    color: #000 !important;
    user-select: text !important;
}

.modal-content input::placeholder {
    color: #666 !important;
}

/* Fix modal overlay để không bị văng khi bôi đen */
.modal-overlay {
    user-select: none !important;
    -webkit-user-select: none !important;
    -moz-user-select: none !important;
    -ms-user-select: none !important;
}

.modal-overlay .modal-content {
    user-select: text !important;
    -webkit-user-select: text !important;
    -moz-user-select: text !important;
    -ms-user-select: text !important;
}

/* Đổi màu chữ trong search và filter */
.search-section input,
.search-section select {
    color: #000 !important;
}

.search-section input::placeholder {
    color: #666 !important;
}
</style>
