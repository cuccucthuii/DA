<template>
  <div class="auth-status">
    <h3>Trạng thái Authentication</h3>
    
    <div class="status-card">
      <div class="status-item">
        <span class="label">Đăng nhập:</span>
        <span :class="['value', isLoggedIn ? 'success' : 'error']">
          {{ isLoggedIn ? 'Đã đăng nhập' : 'Chưa đăng nhập' }}
        </span>
      </div>
      
      <div v-if="isLoggedIn" class="status-item">
        <span class="label">Tên người dùng:</span>
        <span class="value">{{ userName }}</span>
      </div>
      
      <div v-if="isLoggedIn" class="status-item">
        <span class="label">Role:</span>
        <span class="value">{{ userRole }}</span>
      </div>
      
      <div v-if="isLoggedIn" class="status-item">
        <span class="label">Quyền Admin:</span>
        <span :class="['value', isAdmin ? 'success' : 'info']">
          {{ isAdmin ? 'Có' : 'Không' }}
        </span>
      </div>
      
      <div v-if="isLoggedIn" class="status-item">
        <span class="label">Token:</span>
        <span class="value token">{{ token ? `${token.substring(0, 20)}...` : 'Không có' }}</span>
      </div>
    </div>
    
    <div class="actions">
      <button v-if="!isLoggedIn" @click="showLoginModal" class="btn btn-primary">
        Đăng nhập
      </button>
      <button v-if="isLoggedIn" @click="handleLogout" class="btn btn-danger">
        Đăng xuất
      </button>
      <button @click="refreshToken" class="btn btn-secondary">
        Refresh Token
      </button>
      <button @click="clearAuth" class="btn btn-warning">
        Clear Auth
      </button>
    </div>
    
    <div class="localStorage-info">
      <h4>LocalStorage Info:</h4>
      <pre>{{ localStorageInfo }}</pre>
    </div>
  </div>
</template>

<script setup>
import { computed, ref } from 'vue'
import { useAuth } from '../composables/useAuth'

const { 
  isLoggedIn, 
  userInfo, 
  userRole, 
  userName, 
  isAdmin, 
  token,
  logout, 
  clearAuth, 
  refreshToken 
} = useAuth()

const localStorageInfo = computed(() => {
  return {
    isLoggedIn: localStorage.getItem('isLoggedIn'),
    userInfo: localStorage.getItem('userInfo'),
    token: localStorage.getItem('token')
  }
})

function showLoginModal() {
  // Emit event to parent to show login modal
  // This would be handled by the parent component
  console.log('Show login modal')
}

async function handleLogout() {
  await logout()
  console.log('Logged out successfully')
}
</script>

<style scoped>
.auth-status {
  padding: 20px;
  background: #f8f9fa;
  border-radius: 12px;
  margin: 20px 0;
}

.auth-status h3 {
  margin: 0 0 20px 0;
  color: #333;
  font-size: 24px;
}

.status-card {
  background: white;
  border-radius: 8px;
  padding: 20px;
  margin-bottom: 20px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
}

.status-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px solid #eee;
}

.status-item:last-child {
  border-bottom: none;
}

.label {
  font-weight: 600;
  color: #666;
}

.value {
  font-weight: 500;
}

.value.success {
  color: #28a745;
}

.value.error {
  color: #dc3545;
}

.value.info {
  color: #17a2b8;
}

.value.token {
  font-family: monospace;
  font-size: 12px;
  background: #f8f9fa;
  padding: 2px 6px;
  border-radius: 4px;
}

.actions {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
  flex-wrap: wrap;
}

.btn {
  padding: 8px 16px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 500;
  transition: all 0.2s;
}

.btn-primary {
  background: #007bff;
  color: white;
}

.btn-primary:hover {
  background: #0056b3;
}

.btn-danger {
  background: #dc3545;
  color: white;
}

.btn-danger:hover {
  background: #c82333;
}

.btn-secondary {
  background: #6c757d;
  color: white;
}

.btn-secondary:hover {
  background: #545b62;
}

.btn-warning {
  background: #ffc107;
  color: #212529;
}

.btn-warning:hover {
  background: #e0a800;
}

.localStorage-info {
  background: #f8f9fa;
  border-radius: 8px;
  padding: 15px;
}

.localStorage-info h4 {
  margin: 0 0 10px 0;
  color: #333;
}

.localStorage-info pre {
  background: #e9ecef;
  padding: 10px;
  border-radius: 4px;
  font-size: 12px;
  overflow-x: auto;
  margin: 0;
}
</style>
