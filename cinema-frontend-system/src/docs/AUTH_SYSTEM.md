# Hệ thống Authentication - Duy trì trạng thái Login

## Tổng quan

Hệ thống authentication đã được cải tiến để duy trì trạng thái đăng nhập trong toàn bộ ứng dụng Vue.js sử dụng Pinia store và localStorage.

## Cấu trúc

### 1. Pinia Store (`src/stores/auth.js`)
- Quản lý trạng thái authentication toàn cục
- Tự động đồng bộ với localStorage
- Hỗ trợ refresh token
- Xử lý Google Login

### 2. Composable (`src/composables/useAuth.js`)
- Cung cấp interface dễ sử dụng cho các component
- Reactive state và actions

### 3. API Interceptors (`src/services/api.js`)
- Tự động thêm token vào headers
- Xử lý lỗi 401 và refresh token
- Retry request sau khi refresh thành công

## Tính năng chính

### ✅ Duy trì trạng thái login
- Tự động khôi phục trạng thái từ localStorage khi khởi động app
- Đồng bộ trạng thái giữa các tab/window
- Persist qua các lần refresh trang

### ✅ Token Management
- Tự động thêm Bearer token vào API requests
- Refresh token khi hết hạn
- Clear auth khi token không hợp lệ

### ✅ Role-based Access Control
- Kiểm tra quyền admin/user
- Router guards tự động redirect theo role
- Hỗ trợ nhiều role (admin, staff, employee, etc.)

### ✅ Google Login Integration
- Tích hợp với Google OAuth
- Tự động lưu thông tin user từ Google

## Cách sử dụng

### Trong Component

```vue
<script setup>
import { useAuth } from '@/composables/useAuth'

const { 
  isLoggedIn, 
  userInfo, 
  userRole, 
  isAdmin, 
  login, 
  logout 
} = useAuth()

// Kiểm tra trạng thái đăng nhập
if (isLoggedIn.value) {
  console.log('User đã đăng nhập:', userInfo.value)
}

// Kiểm tra quyền admin
if (isAdmin.value) {
  console.log('User có quyền admin')
}

// Đăng xuất
async function handleLogout() {
  await logout()
  // User sẽ được redirect về trang chủ
}
</script>
```

### Trong Router Guards

```javascript
import { useAuthStore } from '@/stores/auth'

router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()
  
  if (to.meta.requiresAuth && !authStore.isLoggedIn) {
    next('/')
  } else {
    next()
  }
})
```

## API Endpoints cần thiết

Để hệ thống hoạt động đầy đủ, backend cần cung cấp:

1. **POST /api/auth/login** - Đăng nhập
2. **POST /api/auth/register** - Đăng ký
3. **POST /api/auth/logout** - Đăng xuất
4. **GET /api/auth/validate** - Kiểm tra token hợp lệ
5. **POST /api/auth/refresh** - Refresh token

## Cấu trúc dữ liệu

### User Info trong localStorage
```json
{
  "id": 1,
  "username": "user123",
  "email": "user@example.com",
  "role": "user",
  "firstName": "John",
  "lastName": "Doe",
  "phone": "0123456789"
}
```

### Token Response
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "username": "user123",
    "email": "user@example.com",
    "role": "user"
  }
}
```

## Bảo mật

- Token được lưu trong localStorage (có thể nâng cấp lên httpOnly cookies)
- Tự động clear auth khi token hết hạn
- Xử lý lỗi 401 và redirect về trang chủ
- Validate token trước khi thực hiện API calls

## Troubleshooting

### Lỗi thường gặp

1. **Token không được thêm vào headers**
   - Kiểm tra localStorage có token không
   - Kiểm tra auth store đã được initialize chưa

2. **Redirect loop**
   - Kiểm tra router guards
   - Đảm bảo auth store được khởi tạo đúng

3. **Google Login không hoạt động**
   - Kiểm tra Google OAuth configuration
   - Kiểm tra callback URL

### Debug

```javascript
// Kiểm tra trạng thái auth
console.log('Auth state:', {
  isLoggedIn: authStore.isLoggedIn,
  userInfo: authStore.userInfo,
  token: authStore.token
})

// Kiểm tra localStorage
console.log('localStorage:', {
  isLoggedIn: localStorage.getItem('isLoggedIn'),
  userInfo: localStorage.getItem('userInfo'),
  token: localStorage.getItem('token')
})
```

## Nâng cấp trong tương lai

- [ ] Sử dụng httpOnly cookies thay vì localStorage
- [ ] Implement refresh token rotation
- [ ] Thêm 2FA support
- [ ] Session timeout warning
- [ ] Multi-device session management
