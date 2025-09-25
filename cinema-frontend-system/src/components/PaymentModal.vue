<template>
  <transition name="modal-fade">
    <div v-if="show" class="modal-overlay" @click.self="closeModal">
      <div class="modal-container">
        <!-- Close button -->
        <button class="close-btn" @click="closeModal">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none">
            <path d="M18 6L6 18M6 6L18 18" stroke="currentColor" stroke-width="2" stroke-linecap="round"
              stroke-linejoin="round" />
          </svg>
        </button>

        <!-- Modal content -->
        <div class="modal-content">
          <div class="payment-header">
            <h2>💳 Thanh toán</h2>
            <div class="total-amount">
              Tổng tiền: <span class="amount">{{ formatCurrency(result.tongThanhToan) }}</span>
            </div>
          </div>

          <div class="payment-methods">
            <h3>Chọn phương thức thanh toán:</h3>
            <div class="payment-options">

              <label class="payment-option" :class="{ active: selectedMethod === 'vnpay' }">
                <input type="radio" v-model="selectedMethod" value="vnpay" />
                <div class="option-content">
                  <div class="option-icon">🏦</div>
                  <div class="option-text">
                    <div class="option-name">VNPay</div>
                    <div class="option-desc">Thanh toán qua VNPay</div>
                  </div>
                </div>
              </label>

              <label class="payment-option" :class="{ active: selectedMethod === 'cash' }">
                <input type="radio" v-model="selectedMethod" value="cash" />
                <div class="option-content">
                  <div class="option-icon">💵</div>
                  <div class="option-text">
                    <div class="option-name">Tiền mặt</div>
                    <div class="option-desc">Thanh toán tại rạp</div>
                  </div>
                </div>
              </label>
            </div>
          </div>

          <div class="payment-actions">
            <button class="btn-cancel" @click="closeModal">Hủy</button>
            <button class="btn-pay" @click="processPayment" :disabled="!selectedMethod || isLoading">
              <span v-if="isLoading">Đang xử lý...</span>
              <span v-else>Thanh toán</span>
            </button>
          </div>
        </div>
      </div>
    </div>
  </transition>
</template>

<script setup>
import { ref, watch } from 'vue'
import { createSeats } from '../services/seatService'
import { useRouter, useRoute } from 'vue-router'

const router = useRouter()

const props = defineProps({
  show: {
    type: Boolean,
    default: false
  },
  suatchieu: {
    type: Object,
    default: () => ({})
  },
  selectedSeats: {
    type: Array,
    default: () => []
  },
  selectedVoucherid: {
    type: String,
    default: ''
  },
  selectedCombos: {
    type: Array,
    default: () => []
  },
  totalAmount: {
    type: Number,
    default: 0
  }
})

const emit = defineEmits(['close', 'payment-success'])

const selectedMethod = ref('')
const result = ref({});
const isLoading = ref(false)

watch(
  () => props.show,
  async (newVal) => {
    if (newVal) {
      // chỉ gọi API khi modal mở
      const payload = {
        danhSachIdGheNgoi: props.selectedSeats,
        idLichChieu: props.suatchieu?.idSuatChieu ?? null,
        idKhachHang: 18,
        doAnKems: props.selectedCombos.map(c => ({
          idCombo: c.id,
          soLuong: c.quantity
        })),
        idVoucher: props.selectedVoucherid || null
      }
      try {
        isLoading.value = true
        const res = await createSeats(payload)
        result.value = res.data
      } catch (e) {
        console.error(e)
      } finally {
        isLoading.value = false
      }
    }
  },
  { immediate: true } // nếu muốn chạy ngay lần đầu
)

function closeModal() {
  emit('close')
}

function formatCurrency(amount) {
  return amount.toLocaleString('vi-VN') + ' ₫'
}

async function processPayment() {
  if (!selectedMethod.value) {
    alert('Vui lòng chọn phương thức thanh toán!')
    return
  }

  isLoading.value = true

  try {
    if (selectedMethod.value == 'vnpay') {

      fetch(result.value.urlThanhToan, { method: 'GET' })
        .then(res => res.text()) // hoặc res.json() tùy server trả gì
        .then(data => {
          window.location.href = data;
        });
    } else {
      router.push({ name: 'paymentSuccess' })
    }

  } catch (error) {
    console.error('Payment error:', error)
    alert('Lỗi thanh toán! Vui lòng thử lại.')
  } finally {
    isLoading.value = false
  }
}
</script>

<style scoped>
.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.7);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2000;
  backdrop-filter: blur(4px);
}

.modal-container {
  position: relative;
  width: 90%;
  max-width: 500px;
  max-height: 90vh;
  overflow: hidden;
}

.close-btn {
  position: absolute;
  top: 20px;
  right: 20px;
  background: rgba(255, 255, 255, 0.1);
  border: none;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  color: white;
  z-index: 10;
  transition: all 0.2s;
}

.close-btn:hover {
  background: rgba(255, 255, 255, 0.2);
  transform: scale(1.1);
}

.modal-content {
  background: linear-gradient(135deg, #ffffff 0%, #f8f9fa 100%);
  border-radius: 20px;
  padding: 40px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}

.payment-header {
  text-align: center;
  margin-bottom: 30px;
}

.payment-header h2 {
  font-size: 28px;
  font-weight: 700;
  color: #333;
  margin: 0 0 15px 0;
}

.total-amount {
  font-size: 18px;
  color: #666;
}

.amount {
  font-size: 24px;
  font-weight: 700;
  color: #ff6b6b;
}

.payment-methods h3 {
  font-size: 18px;
  font-weight: 600;
  color: #333;
  margin-bottom: 20px;
}

.payment-options {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 30px;
}

.payment-option {
  display: flex;
  align-items: center;
  padding: 16px;
  border: 2px solid #e1e5e9;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.2s;
  background: #f8f9fa;
}

.payment-option:hover {
  border-color: #48dbfb;
  background: #f0f8ff;
}

.payment-option.active {
  border-color: #48dbfb;
  background: #e3f2fd;
  box-shadow: 0 0 0 3px rgba(72, 219, 251, 0.1);
}

.payment-option input[type="radio"] {
  display: none;
}

.option-content {
  display: flex;
  align-items: center;
  gap: 12px;
  width: 100%;
}

.option-icon {
  font-size: 24px;
  width: 40px;
  text-align: center;
}

.option-text {
  flex: 1;
}

.option-name {
  font-size: 16px;
  font-weight: 600;
  color: #333;
  margin-bottom: 4px;
}

.option-desc {
  font-size: 14px;
  color: #666;
}

.payment-actions {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
}

.btn-cancel {
  padding: 12px 24px;
  border: 2px solid #e1e5e9;
  border-radius: 8px;
  background: #f8f9fa;
  color: #666;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-cancel:hover {
  background: #e9ecef;
  border-color: #adb5bd;
}

.btn-pay {
  padding: 12px 24px;
  border: none;
  border-radius: 8px;
  background: linear-gradient(135deg, #48dbfb 0%, #667eea 100%);
  color: white;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  box-shadow: 0 4px 12px rgba(72, 219, 251, 0.3);
}

.btn-pay:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(72, 219, 251, 0.4);
}

.btn-pay:disabled {
  opacity: 0.7;
  cursor: not-allowed;
  transform: none;
}

/* Animation */
.modal-fade-enter-active,
.modal-fade-leave-active {
  transition: opacity 0.3s ease;
}

.modal-fade-enter-from,
.modal-fade-leave-to {
  opacity: 0;
}

.modal-fade-enter-active .modal-container,
.modal-fade-leave-active .modal-container {
  transition: transform 0.3s ease;
}

.modal-fade-enter-from .modal-container {
  transform: scale(0.9) translateY(20px);
}

.modal-fade-leave-to .modal-container {
  transform: scale(0.9) translateY(20px);
}

/* Responsive */
@media (max-width: 768px) {
  .modal-content {
    padding: 30px 20px;
  }

  .payment-header h2 {
    font-size: 24px;
  }

  .amount {
    font-size: 20px;
  }
}
</style>
