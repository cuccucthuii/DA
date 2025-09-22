import { computed } from 'vue'
import { useAuthStore } from '../stores/auth'

export function useAuth() {
  const authStore = useAuthStore()

  // Reactive getters
  const isLoggedIn = computed(() => authStore.isLoggedIn)
  const userInfo = computed(() => authStore.userInfo)
  const userRole = computed(() => authStore.userRole)
  const userName = computed(() => authStore.userName)
  const isAdmin = computed(() => authStore.isAdmin)
  const isLoading = computed(() => authStore.isLoading)

  // Actions
  const login = authStore.login
  const logout = authStore.logout
  const clearAuth = authStore.clearAuth
  const updateUserInfo = authStore.updateUserInfo
  const setAuthFromGoogleLogin = authStore.setAuthFromGoogleLogin
  const refreshToken = authStore.refreshToken
  const hasRole = authStore.hasRole

  return {
    // State
    isLoggedIn,
    userInfo,
    userRole,
    userName,
    isAdmin,
    isLoading,
    
    // Actions
    login,
    logout,
    clearAuth,
    updateUserInfo,
    setAuthFromGoogleLogin,
    refreshToken,
    hasRole
  }
}
