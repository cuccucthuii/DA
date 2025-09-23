<template>
  <div class="payment-page">
    <div class="page-header">
      <h1>💰 Thanh Toán VNPay</h1>
      <p>Xác nhận thông tin vé và thanh toán qua VNPay.</p>
    </div>

    <div v-if="loaded" class="ticket-summary">
      <h2>🎬 Thông Tin Vé</h2>
      <p><strong>Phim:</strong> {{ schedule?.tenPhim || "Đang tải..." }}</p>
      <p>
        <strong>Phòng:</strong> {{ schedule?.tenPhongChieu || "Đang tải..." }}
      </p>
      <p>
        <strong>Ngày chiếu:</strong> {{ schedule?.ngayChieu || "Đang tải..." }}
      </p>
      <p><strong>Giờ:</strong> {{ schedule?.gioChieu || "Đang tải..." }}</p>
      <p><strong>Ghế:</strong> {{ seatNames }}</p>
      <p><strong>Tổng tiền:</strong> {{ formatCurrency(totalPrice) }}</p>
    </div>

    <p v-else>🔄 Đang tải thông tin...</p>

    <button
      class="btn-confirm"
      :disabled="!loaded || saving"
      @click="initiateVNPayPayment"
    >
      <span v-if="saving">Đang xử lý...</span>
      <span v-else>✅ Thanh toán qua VNPay</span>
    </button>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from "vue";
import { useRoute, useRouter } from "vue-router";
import { fetchScheduleById } from "@/services/posService";
import { createVNPayPayment } from "@/services/vnpay";

const route = useRoute();
const router = useRouter();

const scheduleId = route.query.scheduleId;
const seatIds = route.query.seatIds?.split(",") || [];
const invoiceId = route.query.invoiceId;
const total = Number(route.query.total);

const schedule = ref(null);
const loaded = ref(false);
const saving = ref(false);

const totalPrice = computed(() => total || seatIds.length * 70000);
const seatNames = computed(() => seatIds.join(", "));

function formatCurrency(amount) {
  return new Intl.NumberFormat("vi-VN", {
    style: "currency",
    currency: "VND",
  }).format(amount);
}

onMounted(async () => {
  console.log("🔍 Query params:", { scheduleId, invoiceId, seatIds, total });
  if (!scheduleId || !invoiceId || !seatIds.length) {
    console.error("❌ Missing required query params");
    router.push({ name: "Booking", query: { error: "missing_params" } });
    return;
  }

  try {
    const res = await fetchScheduleById(scheduleId);
    console.log("📡 Schedule API response:", res);
    schedule.value = res.data;
    loaded.value = true;
  } catch (err) {
    console.error("❌ Error loading schedule:", err);
    router.push({ name: "Booking", query: { error: "load_schedule_failed" } });
  }
});

async function initiateVNPayPayment() {
  saving.value = true;
  try {
    const payload = {
      invoiceId: Number(invoiceId),
      amount: totalPrice.value,
      orderInfo: `Thanh toán hóa đơn #${invoiceId} cho phim ${
        schedule.value?.tenPhim || "N/A"
      }`,
      returnUrl: `${window.location.origin}/payment-success`,
    };
    console.log("💳 Sending VNPay payload:", payload);
    const response = await createVNPayPayment(payload);
    console.log("📡 VNPay API response:", response);
    if (response.data && response.data.paymentUrl) {
      console.log("✅ Redirecting to VNPay URL:", response.data.paymentUrl);
      window.location.href = response.data.paymentUrl;
    } else {
      throw new Error("Không nhận được URL thanh toán");
    }
  } catch (err) {
    console.error("❌ Error initiating VNPay payment:", err);
    alert("Lỗi khi khởi tạo thanh toán VNPay. Vui lòng thử lại!");
    router.push({ name: "Booking", query: { error: "payment_failed" } });
  } finally {
    saving.value = false;
  }
}
</script>

<style scoped>
.payment-page {
  max-width: 800px;
  margin: 40px auto;
  padding: 20px;
  background: linear-gradient(135deg, #232526 0%, #414345 100%);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(72, 219, 251, 0.1);
  color: #fff;
  font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
}

.page-header {
  text-align: center;
  margin-bottom: 32px;
}

.page-header h1 {
  font-size: 32px;
  font-weight: 800;
  color: #48dbfb;
  margin-bottom: 12px;
}

.page-header p {
  font-size: 16px;
  color: #b2bec3;
}

.ticket-summary {
  background: #18191a;
  border-radius: 12px;
  padding: 24px;
  margin-bottom: 24px;
  border: 1px solid #48dbfb33;
}

.ticket-summary h2 {
  font-size: 24px;
  color: #feca57;
  margin-bottom: 16px;
}

.ticket-summary p {
  font-size: 16px;
  margin: 8px 0;
  color: #fff;
}

.ticket-summary p strong {
  color: #48dbfb;
  margin-right: 8px;
}

.btn-confirm {
  display: block;
  width: 100%;
  padding: 16px;
  background: linear-gradient(90deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
  border: none;
  border-radius: 12px;
  font-size: 18px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 4px 16px rgba(72, 219, 251, 0.3);
}

.btn-confirm:hover:not(:disabled) {
  background: linear-gradient(90deg, #667eea 0%, #48dbfb 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(72, 219, 251, 0.4);
}

.btn-confirm:disabled {
  background: #b2bec3;
  cursor: not-allowed;
  box-shadow: none;
}
</style>
