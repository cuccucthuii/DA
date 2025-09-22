import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { loginUser, logoutUser } from '../services/userService'
import api from '../services/api'

export const useAuthStore = defineStore('auth', () => {
  // State
  const isLoggedIn = ref(false)
  const userInfo = ref(null)
  const token = ref(null)
  const isLoading = ref(false)

  // Getters
  const isAuthenticated = computed(() => isLoggedIn.value && !!token.value)
  const userRole = computed(() => userInfo.value?.role || 'user')
  const userName = computed(() => userInfo.value?.username || userInfo.value?.email || 'User')
  const isAdmin = computed(() => {
    const role = userRole.value?.toLowerCase() || ''
    return role.includes('admin') || 
           role.includes('quan tri') || 
           role.includes('quan ly') || 
           role.includes('employee') || 
           role.includes('staff') || 
           role.includes('nhan vien')
  })

  // Actions
  function initializeAuth() {
    try {
      const storedIsLoggedIn = localStorage.getItem('isLoggedIn')
      const storedUserInfo = localStorage.getItem('userInfo')
      const storedToken = localStorage.getItem('token')

      if (storedIsLoggedIn === 'true' && storedUserInfo && storedToken) {
        isLoggedIn.value = true
        userInfo.value = JSON.parse(storedUserInfo)
        token.value = storedToken
        
        // Set token in axios headers
        api.defaults.headers.common['Authorization'] = `Bearer ${storedToken}`
        
        console.log('Auth initialized from localStorage:', userInfo.value)
      }
    } catch (error) {
      console.error('Error initializing auth:', error)
      clearAuth()
    }
  }

  async function login(credentials) {
    isLoading.value = true
    try {
      const response = await loginUser(credentials)
      
      if (response.data) {
        const { token: authToken, ...userData } = response.data
        
        // Store in state
        isLoggedIn.value = true
        userInfo.value = userData
        token.value = authToken
        
        // Store in localStorage
        localStorage.setItem('isLoggedIn', 'true')
        localStorage.setItem('userInfo', JSON.stringify(userData))
        localStorage.setItem('token', authToken)
        
        // Set token in axios headers
        api.defaults.headers.common['Authorization'] = `Bearer ${authToken}`
        
        console.log('Login successful:', userData)
        return { success: true, data: userData }
      }
    } catch (error) {
      console.error('Login error:', error)
      return { success: false, error: error.message || 'Đăng nhập thất bại' }
    } finally {
      isLoading.value = false
    }
  }

  async function logout() {
    try {
      // Call logout API if token exists
      if (token.value) {
        await logoutUser()
      }
    } catch (error) {
      console.error('Logout API error:', error)
      // Continue with local logout even if API fails
    } finally {
      clearAuth()
    }
  }

  function clearAuth() {
    // Clear state
    isLoggedIn.value = false
    userInfo.value = null
    token.value = null
    
    // Clear localStorage
    localStorage.removeItem('isLoggedIn')
    localStorage.removeItem('userInfo')
    localStorage.removeItem('token')
    
    // Clear axios headers
    delete api.defaults.headers.common['Authorization']
    
    console.log('Auth cleared')
  }

  function updateUserInfo(newUserInfo) {
    if (isLoggedIn.value) {
      userInfo.value = { ...userInfo.value, ...newUserInfo }
      localStorage.setItem('userInfo', JSON.stringify(userInfo.value))
    }
  }

  function setAuthFromGoogleLogin(googleUserData) {
    try {
      // Store in state
      isLoggedIn.value = true
      userInfo.value = googleUserData
      token.value = googleUserData.token || 'google_token'
      
      // Store in localStorage
      localStorage.setItem('isLoggedIn', 'true')
      localStorage.setItem('userInfo', JSON.stringify(googleUserData))
      localStorage.setItem('token', googleUserData.token || 'google_token')
      
      // Set token in axios headers if available
      if (googleUserData.token) {
        api.defaults.headers.common['Authorization'] = `Bearer ${googleUserData.token}`
      }
      
      console.log('Google login successful:', googleUserData)
    } catch (error) {
      console.error('Error setting Google auth:', error)
      clearAuth()
    }
  }

  // Token refresh functionality
  async function refreshToken() {
    if (!token.value) return false
    
    try {
      // Check if token is still valid by making a simple API call
      const response = await api.get('/api/auth/validate')
      
      if (response.status === 200) {
        console.log('Token is still valid')
        return true
      }
      
      return false
    } catch (error) {
      console.error('Token validation failed:', error)
      
      // If validation fails, try to refresh the token
      try {
        const refreshResponse = await api.post('/api/auth/refresh', {
          token: token.value
        })
        
        if (refreshResponse.data && refreshResponse.data.token) {
          const newToken = refreshResponse.data.token
          
          // Update token in state and localStorage
          token.value = newToken
          localStorage.setItem('token', newToken)
          
          // Update axios headers
          api.defaults.headers.common['Authorization'] = `Bearer ${newToken}`
          
          console.log('Token refreshed successfully')
          return true
        }
      } catch (refreshError) {
        console.error('Token refresh failed:', refreshError)
      }
      
      // If all fails, clear auth
      clearAuth()
      return false
    }
  }

  // Check if user has specific role
  function hasRole(role) {
    const userRole = userRole.value?.toLowerCase() || ''
    const checkRole = role.toLowerCase()
    
    return userRole.includes(checkRole) || 
           (checkRole === 'admin' && isAdmin.value)
  }

  return {
    // State
    isLoggedIn,
    userInfo,
    token,
    isLoading,
    
    // Getters
    isAuthenticated,
    userRole,
    userName,
    isAdmin,
    
    // Actions
    initializeAuth,
    login,
    logout,
    clearAuth,
    updateUserInfo,
    setAuthFromGoogleLogin,
    refreshToken,
    hasRole
  }
})
