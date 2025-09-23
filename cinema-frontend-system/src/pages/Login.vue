<template>
    <div class="login-page">
        <AuthModal :show="true" initialTab="login" @close="handleClose" />
    </div>

</template>

<script setup>
import { useRouter } from 'vue-router'
import AuthModal from '../components/AuthModal.vue'

const router = useRouter()

function handleClose() {
    // Close login redirects to home (or previous page if needed)
    router.replace('/home')
}
</script>

<style scoped>
.login-page {
    min-height: 100vh;
    background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
}
</style>
