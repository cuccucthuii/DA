<template>
  <div class="admin-welcome">
    <div class="welcome-card">
      <div class="welcome-icon">
        <svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
          <circle cx="32" cy="32" r="32" fill="url(#grad)" />
          <g>
            <path d="M32 18a10 10 0 1 1 0 20a10 10 0 0 1 0-20z" fill="#fff" />
            <path d="M16 48c0-8.84 7.16-16 16-16s16 7.16 16 16" fill="#fff" />
          </g>
          <defs>
            <linearGradient id="grad" x1="0" y1="0" x2="64" y2="64" gradientUnits="userSpaceOnUse">
              <stop stop-color="#667eea" />
              <stop offset="1" stop-color="#764ba2" />
            </linearGradient>
          </defs>
        </svg>
      </div>
      <h1>Chào mừng Quản trị viên!</h1>
      <p class="subtitle">Bạn đã đăng nhập vào hệ thống quản lý rạp chiếu phim <b>DEV CINEMA</b>.</p>
      <!-- Hiển thị dữ liệu thực tế -->
      <div v-if="loading" class="loading-section">
        <div class="loading-spinner"></div>
        <p>Đang tải dữ liệu...</p>
      </div>

      <div v-else-if="error" class="error-section">
        <p class="error-message">⚠️ {{ error }}</p>
        <p class="fallback-info">Đang hiển thị dữ liệu mẫu</p>
      </div>

      <div v-else class="data-overview">
        <div class="stats-grid">
          <div class="stat-item">
            <div class="stat-number">{{ users.length }}</div>
            <div class="stat-label">Tổng người dùng</div>
          </div>
          <div class="stat-item">
            <div class="stat-number">{{ formatCurrency(totalRevenue) }}</div>
            <div class="stat-label">Tổng doanh thu</div>
          </div>
          <div class="stat-item">
            <div class="stat-number">{{users.filter(u => u.trangThai === 'HOAT_DONG').length}}</div>
            <div class="stat-label">Tài khoản hoạt động</div>
          </div>
        </div>

        <div v-if="users.length > 0" class="recent-users">
          <h3>Danh sách người dùng gần đây:</h3>
          <div class="user-list">
            <div v-for="user in users.slice(0, 3)" :key="user.idUserAccount" class="user-item">
              <span class="user-name">{{ user.tenDangNhap }}</span>
              <span class="user-role">{{ user.vaiTro }}</span>
              <span class="user-status" :class="user.trangThai === 'HOAT_DONG' ? 'active' : 'inactive'">
                {{ user.trangThai === 'HOAT_DONG' ? 'Hoạt động' : 'Không hoạt động' }}
              </span>
            </div>
          </div>
        </div>
      </div>
      <div class="quick-actions">
        <router-link v-if="isAdmin" to="/admin/dashboard" class="quick-btn">
          <span>📊</span> Thống kê doanh thu
        </router-link>
        <router-link v-if="isAdmin" to="/admin/account" class="quick-btn">
          <span>👤</span> Quản lý tài khoản
        </router-link>
        <router-link v-if="isAdmin || isEmployee" to="/admin/movies" class="quick-btn">
          <span>🎬</span> Quản lý phim
        </router-link>
        <router-link v-if="isAdmin || isEmployee" to="/admin/rooms" class="quick-btn">
          <span>🏢</span> Quản lý phòng
        </router-link>
        <router-link v-if="isAdmin" to="/admin/branches" class="quick-btn">
          <span>📍</span> Quản lý rạp
        </router-link>
        <router-link v-if="isAdmin || isEmployee" to="/admin/seats" class="quick-btn">
          <span>💺</span> Quản lý ghế ngồi
        </router-link>
        <router-link v-if="isAdmin || isEmployee" to="/admin/schedule" class="quick-btn">
          <span>🗓️</span> Quản lý lịch chiếu
        </router-link>
        <router-link v-if="isAdmin || isEmployee" to="/admin/bills" class="quick-btn">
          <span>🎟️</span> Quản lý vé phim
        </router-link>
        <router-link v-if="isAdmin || isEmployee" to="/admin/invoices" class="quick-btn">
          <span>🧾</span> Quản lý hóa đơn
        </router-link>
      </div>
      <div class="desc">Hãy chọn chức năng bên trái hoặc sử dụng các nút nhanh bên dưới để bắt đầu quản lý hệ thống.
      </div>
    </div>
  </div>
</template>

<script setup>
// import { ref, computed, onMounted } from 'vue'
// import { useRouter } from 'vue-router'
// let userRole = 'user'
// const router = useRouter()
// try {
//   const userInfo = JSON.parse(localStorage.getItem('userInfo'))
//   userRole = userInfo?.role?.toLowerCase?.() || 'user'
// } catch (e) { }
// function removeVietnameseTones(str) {
//   return str.normalize('NFD').replace(/[  -]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D');
// }
// const normalizedRole = removeVietnameseTones(userRole)
// const isAdmin = computed(() => [
//   'admin', 'administrator', 'quan tri vien', 'quan ly', 'quanly'
// ].includes(normalizedRole))
// const isEmployee = computed(() =>
//   normalizedRole.includes('nhan vien') ||
//   normalizedRole.includes('employee') ||
//   normalizedRole.includes('staff')
// )
// onMounted(() => {
//   if (isEmployee.value) {
//     router.replace('/admin/employee')
//   }
// })
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { fetchUsers } from '../../services/userService'
import { fetchTotalRevenue } from '../../services/statisticsService'
let userRole = 'user'
const router = useRouter()
try {
  const userInfo = JSON.parse(localStorage.getItem('userInfo'))
  userRole = userInfo?.role?.toLowerCase?.() || 'user'
} catch (e) { }
function removeVietnameseTones(str) {
  return str.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D');
}
const normalizedRole = removeVietnameseTones(userRole)
const isAdmin = computed(() =>
  normalizedRole.includes('admin') ||
  normalizedRole.includes('quan tri') ||
  normalizedRole.includes('quan ly')
)
const isEmployee = computed(() =>
  (normalizedRole.includes('nhan vien') ||
    normalizedRole.includes('employee') ||
    normalizedRole.includes('staff')) && !isAdmin.value
)
// State thực tế
const users = ref([])
const totalRevenue = ref(0)
const loading = ref(false)
const error = ref('')

// Load dữ liệu thực tế
async function loadData() {
  loading.value = true
  error.value = ''

  try {
    const userInfoRaw = localStorage.getItem('userInfo')
    const isLoggedIn = localStorage.getItem('isLoggedIn')
    if (!userInfoRaw || !isLoggedIn) {
      throw new Error('Chưa đăng nhập! Vui lòng đăng nhập trước.')
    }

    let token = null
    try {
      const parsed = JSON.parse(userInfoRaw)
      token = parsed.accessToken || parsed.token
    } catch (_) {
      throw new Error('Dữ liệu đăng nhập không hợp lệ!')
    }
    if (!token) {
      throw new Error('Token không tồn tại! Vui lòng đăng nhập lại.')
    }

    const usersResponse = await fetchUsers()
    users.value = usersResponse.data || []

    const revenueResponse = await fetchTotalRevenue()
    totalRevenue.value = revenueResponse.data?.tongDoanhThu || 0
  } catch (err) {
    error.value = err.response?.data?.message || err.message || 'Lỗi khi tải dữ liệu'
    users.value = [
      { idUserAccount: 1, tenDangNhap: 'admin', vaiTro: 'Quản lý', trangThai: 'HOAT_DONG' },
      { idUserAccount: 2, tenDangNhap: 'user1', vaiTro: 'Khách hàng', trangThai: 'HOAT_DONG' },
      { idUserAccount: 3, tenDangNhap: 'staff1', vaiTro: 'Nhân viên bán vé', trangThai: 'HOAT_DONG' }
    ]
    totalRevenue.value = 1500000000
  } finally {
    loading.value = false
  }
}

function formatCurrency(amount) {
  if (!amount) return '0 ₫'
  return amount.toLocaleString('vi-VN') + ' ₫'
}
onMounted(() => {
  if (isEmployee.value) {
    router.replace('/admin/employee')
  } else {
    loadData()
  }
})
</script>

<style scoped>
.admin-welcome {
  min-height: 80vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #e0e7ff 0%, #f8fafc 100%);
}

.welcome-card {
  background: #fff;
  border-radius: 24px;
  box-shadow: 0 8px 40px rgba(102, 126, 234, 0.13), 0 2px 8px rgba(44, 62, 80, 0.08);
  padding: 48px 36px 40px 36px;
  max-width: 480px;
  width: 100%;
  text-align: center;
  position: relative;
  animation: popIn 0.7s cubic-bezier(.4, 2, .6, 1);
}

@keyframes popIn {
  from {
    transform: scale(0.92);
    opacity: 0;
  }

  to {
    transform: scale(1);
    opacity: 1;
  }
}

.welcome-icon {
  margin-bottom: 18px;
  display: flex;
  justify-content: center;
  align-items: center;
  animation: bounceIn 1.2s;
}

@keyframes bounceIn {
  0% {
    transform: scale(0.7);
    opacity: 0;
  }

  60% {
    transform: scale(1.15);
    opacity: 1;
  }

  100% {
    transform: scale(1);
  }
}

h1 {
  font-size: 2.2rem;
  font-weight: 900;
  background: linear-gradient(90deg, #667eea 10%, #764ba2 90%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  margin-bottom: 10px;
  letter-spacing: 1px;
}

.subtitle {
  font-size: 1.1rem;
  color: #5f5f5f;
  margin-bottom: 28px;
}

.quick-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
  justify-content: center;
  margin-bottom: 24px;
}

.quick-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;
  font-weight: 700;
  font-size: 1rem;
  border: none;
  border-radius: 12px;
  padding: 12px 22px;
  box-shadow: 0 2px 12px rgba(102, 126, 234, 0.10);
  text-decoration: none;
  transition: background 0.2s, transform 0.2s;
}

.quick-btn:hover {
  background: linear-gradient(135deg, #764ba2 0%, #667eea 100%);
  transform: translateY(-2px) scale(1.04);
}

.desc {
  color: #7f8c8d;
  font-size: 1rem;
  margin-top: 10px;
}

/* Loading section */
.loading-section {
  text-align: center;
  padding: 20px;
  margin: 20px 0;
}

.loading-spinner {
  width: 40px;
  height: 40px;
  border: 4px solid #f3f3f3;
  border-top: 4px solid #667eea;
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin: 0 auto 16px;
}

@keyframes spin {
  0% {
    transform: rotate(0deg);
  }

  100% {
    transform: rotate(360deg);
  }
}

/* Error section */
.error-section {
  text-align: center;
  padding: 20px;
  margin: 20px 0;
  background: #fff5f5;
  border-radius: 12px;
  border: 1px solid #fed7d7;
}

.error-message {
  color: #e53e3e;
  font-weight: 600;
  margin-bottom: 8px;
}

.fallback-info {
  color: #718096;
  font-size: 0.9rem;
}

/* Data overview */
.data-overview {
  margin: 24px 0;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 16px;
  margin-bottom: 24px;
}

.stat-item {
  background: linear-gradient(135deg, #f7fafc 0%, #edf2f7 100%);
  border-radius: 12px;
  padding: 20px;
  text-align: center;
  border: 1px solid #e2e8f0;
}

.stat-number {
  font-size: 24px;
  font-weight: 700;
  color: #2d3748;
  margin-bottom: 4px;
}

.stat-label {
  font-size: 14px;
  color: #718096;
  font-weight: 500;
}

/* Recent users */
.recent-users {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 20px;
  margin-top: 20px;
}

.recent-users h3 {
  margin: 0 0 16px 0;
  color: #2d3748;
  font-size: 18px;
  font-weight: 600;
}

.user-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.user-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: white;
  padding: 12px 16px;
  border-radius: 8px;
  border: 1px solid #e2e8f0;
}

.user-name {
  font-weight: 600;
  color: #2d3748;
}

.user-role {
  color: #4a5568;
  font-size: 14px;
}

.user-status {
  padding: 4px 8px;
  border-radius: 6px;
  font-size: 12px;
  font-weight: 600;
}

.user-status.active {
  background: #c6f6d5;
  color: #22543d;
}

.user-status.inactive {
  background: #fed7d7;
  color: #742a2a;
}

@media (max-width: 600px) {
  .welcome-card {
    padding: 24px 8px 24px 8px;
    max-width: 98vw;
  }

  h1 {
    font-size: 1.3rem;
  }

  .quick-btn {
    font-size: 0.95rem;
    padding: 10px 10px;
  }
}
</style>