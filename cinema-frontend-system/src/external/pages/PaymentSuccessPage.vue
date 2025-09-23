<template>
  <div class="success-container">
    <div class="success-content">
      <div class="success-icon">
        <div class="checkmark">{{ success ? "✓" : "✗" }}</div>
      </div>

      <h1>{{ success ? "Thanh toán thành công!" : "Thanh toán thất bại" }}</h1>
      <p class="success-message">
        {{
          success
            ? "Cảm ơn bạn đã sử dụng dịch vụ của chúng tôi. Vé điện tử đã được gửi về email của bạn."
            : "Thanh toán không thành công. Vui lòng thử lại."
        }}
      </p>

      <div v-if="success" class="transaction-info">
        <div class="info-item">
          <span class="label">Mã giao dịch:</span>
          <span class="value">{{ transactionId || "N/A" }}</span>
        </div>
        <div class="info-item">
          <span class="label">Số hóa đơn:</span>
          <span class="value">{{ invoiceNumber || "N/A" }}</span>
        </div>
        <div class="info-item">
          <span class="label">Số tiền:</span>
          <span class="value">{{ formatCurrency(amount) }}</span>
        </div>
        <div class="info-item">
          <span class="label">Thời gian:</span>
          <span class="value">{{ currentDateTime }}</span>
        </div>
        <div class="info-item">
          <span class="label">Ngân hàng:</span>
          <span class="value">{{ bankCode || "N/A" }}</span>
        </div>
      </div>

      <div class="success-actions">
        <button class="btn-home" @click="goHome">🏠 Về trang chủ</button>
        <button class="btn-booking" @click="bookAnother">🎬 Đặt vé khác</button>
      </div>

      <div v-if="success" class="success-note">
        <p>💌 Vé điện tử và thông tin chi tiết đã được gửi về email của bạn.</p>
        <p>🎟️ Vui lòng mang theo giấy tờ tùy thân khi đến rạp.</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from "vue";
import { useRouter, useRoute } from "vue-router";
import { verifyVNPayReturn } from "@/services/vnpay";

const router = useRouter();
const route = useRoute();

const transactionId = ref("");
const invoiceNumber = ref("");
const amount = ref(0);
const currentDateTime = ref("");
const bankCode = ref("");
const success = ref(false);

function formatCurrency(amount) {
  return new Intl.NumberFormat("vi-VN", {
    style: "currency",
    currency: "VND",
  }).format(amount / 100);
}

function goHome() {
  localStorage.removeItem("bookingData");
  router.push({ name: "Home" });
}

function bookAnother() {
  localStorage.removeItem("bookingData");
  router.push({ name: "Booking" });
}

onMounted(async () => {
  try {
    const query = route.query;
    transactionId.value = query.vnp_TxnRef || "N/A";
    invoiceNumber.value =
      query.vnp_OrderInfo?.split("#")[1]?.split(" ")[0] || "N/A";
    amount.value = parseInt(query.vnp_Amount) || 0;
    bankCode.value = query.vnp_BankCode || "N/A";

    console.log("🔍 VNPay return query:", query);
    const response = await verifyVNPayReturn(query);
    console.log("📡 VNPay verify response:", response);
    if (response.data && response.data.success) {
      success.value = true;
      localStorage.removeItem("bookingData");
    } else {
      success.value = false;
      console.error("❌ VNPay verification failed:", response.data?.message);
    }

    const now = new Date();
    currentDateTime.value = now.toLocaleString("vi-VN");
  } catch (err) {
    console.error("❌ Error verifying VNPay payment:", err);
    success.value = false;
  }
});
</script>

<style scoped>
.success-container {
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: linear-gradient(135deg, #18191a 0%, #232526 100%);
  padding: 20px;
  font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
}

.success-content {
  max-width: 600px;
  width: 100%;
  background: linear-gradient(135deg, #232526 0%, #414345 100%);
  border-radius: 16px;
  padding: 32px;
  box-shadow: 0 8px 32px rgba(72, 219, 251, 0.1);
  text-align: center;
  color: #fff;
}

.success-icon {
  width: 80px;
  height: 80px;
  margin: 0 auto 24px;
  display: flex;
  justify-content: center;
  align-items: center;
}

.checkmark {
  width: 100%;
  height: 100%;
  background: #27ae60;
  border-radius: 50%;
  display: flex;
  justify-content: center;
  align-items: center;
  font-size: 48px;
  font-weight: bold;
  color: #fff;
  box-shadow: 0 4px 16px rgba(39, 174, 96, 0.4);
}

.checkmark.error {
  background: #e74c3c;
  box-shadow: 0 4px 16px rgba(231, 76, 60, 0.4);
}

h1 {
  font-size: 32px;
  font-weight: 800;
  color: #48dbfb;
  margin-bottom: 16px;
}

.success-message {
  font-size: 18px;
  color: #b2bec3;
  margin-bottom: 24px;
}

.transaction-info {
  background: #18191a;
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 24px;
  border: 1px solid #48dbfb33;
}

.info-item {
  display: flex;
  justify-content: space-between;
  padding: 12px 0;
  border-bottom: 1px solid #333;
}

.info-item:last-child {
  border-bottom: none;
}

.label {
  color: #feca57;
  font-weight: 600;
}

.value {
  color: #fff;
}

.success-actions {
  display: flex;
  gap: 16px;
  justify-content: center;
  margin-bottom: 24px;
}

.btn-home,
.btn-booking {
  padding: 12px 24px;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 700;
  border: none;
  cursor: pointer;
  transition: all 0.3s ease;
}

.btn-home {
  background: linear-gradient(90deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
}

.btn-home:hover {
  background: linear-gradient(90deg, #667eea 0%, #48dbfb 100%);
  transform: translateY(-2px);
}

.btn-booking {
  background: #232526;
  color: #48dbfb;
  border: 2px solid #48dbfb;
}

.btn-booking:hover {
  background: #48dbfb;
  color: #fff;
  transform: translateY(-2px);
}

.success-note {
  font-size: 16px;
  color: #b2bec3;
  line-height: 1.6;
}

.success-note p {
  margin: 8px 0;
}
</style>
