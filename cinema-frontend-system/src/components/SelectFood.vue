<template>
  <div class="combo-selection-page dark-mode">
    <div class="combo-container">
      <h1 class="combo-title">🍿 Chọn Combo Đồ Ăn</h1>
      <p class="combo-subtitle">Thưởng thức bữa tiệc điện ảnh trọn vẹn</p>

      <div class="combo-grid">
        <div
          v-for="combo in combos"
          :key="combo.id"
          class="combo-card dark-box"
        >
          <div class="combo-image">
            <img :src="comboImage" :alt="combo.name" class="combo-img" />
          </div>

          <div class="combo-content">
            <h3 class="combo-name">{{ combo.name }}</h3>
            <p class="combo-description">{{ combo.description }}</p>
            <div class="combo-price">{{ formatCurrency(combo.price) }}</div>

            <div class="quantity-controls">
              <button
                class="quantity-btn"
                @click="decreaseQuantity(combo.id)"
                :disabled="getQuantity(combo.id) === 0"
              >
                -
              </button>
              <span class="quantity-display">{{ getQuantity(combo.id) }}</span>
              <button class="quantity-btn" @click="increaseQuantity(combo.id)">
                +
              </button>
            </div>
          </div>
        </div>
      </div>

      <div class="selected-summary" v-if="totalItems > 0">
        <div class="summary-content">
          <span class="total-items">Đã chọn: {{ totalItems }} combo</span>
          <span class="total-price"
            >Tổng: {{ formatCurrency(totalPrice) }}</span
          >
        </div>
        <button class="btn-continue" @click="continueToPayment">
          Tiếp tục thanh toán
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from "vue";
import comboImage from "@/assets/img/combo.png";

// Dữ liệu fake các combo
const combos = ref([
  {
    id: 1,
    name: "Combo Classic",
    description: "1 bắp vừa + 2 nước ngọt",
    price: 85000,
  },
  {
    id: 2,
    name: "Combo Family",
    description: "2 bắp lớn + 4 nước ngọt + 1 snack",
    price: 180000,
  },
  {
    id: 3,
    name: "Combo Couple",
    description: "1 bắp lớn + 2 nước ngọt + 1 snack",
    price: 120000,
  },
  {
    id: 4,
    name: "Combo Solo",
    description: "1 bắp nhỏ + 1 nước ngọt",
    price: 65000,
  },
  {
    id: 5,
    name: "Combo Premium",
    description: "2 bắp lớn + 4 nước premium + 2 snack cao cấp",
    price: 250000,
  },
  {
    id: 6,
    name: "Combo Kids",
    description: "1 bắp nhỏ + 1 nước + 1 kẹo",
    price: 55000,
  },
]);

// State quản lý số lượng từng combo
const selectedCombos = ref({});

// Hàm tăng số lượng
function increaseQuantity(comboId) {
  if (!selectedCombos.value[comboId]) {
    selectedCombos.value[comboId] = 0;
  }
  selectedCombos.value[comboId]++;
}

// Hàm giảm số lượng
function decreaseQuantity(comboId) {
  if (selectedCombos.value[comboId] && selectedCombos.value[comboId] > 0) {
    selectedCombos.value[comboId]--;
  }
}

// Lấy số lượng của combo
function getQuantity(comboId) {
  return selectedCombos.value[comboId] || 0;
}

// Tính tổng số combo đã chọn
const totalItems = computed(() => {
  return Object.values(selectedCombos.value).reduce((total, quantity) => {
    return total + quantity;
  }, 0);
});

// Tính tổng tiền
const totalPrice = computed(() => {
  return combos.value.reduce((total, combo) => {
    const quantity = selectedCombos.value[combo.id] || 0;
    return total + combo.price * quantity;
  }, 0);
});

// Format tiền tệ
function formatCurrency(amount) {
  return amount.toLocaleString("vi-VN") + " ₫";
}

// Xử lý tiếp tục thanh toán
function continueToPayment() {
  // Lấy danh sách combo đã chọn (chỉ những combo có số lượng > 0)
  const selectedItems = combos.value
    .filter((combo) => selectedCombos.value[combo.id] > 0)
    .map((combo) => ({
      id: combo.id,
      quantity: selectedCombos.value[combo.id],
      name: combo.name,
      price: combo.price,
    }));

  console.log("Combo đã chọn:", selectedItems);

  // Ở đây bạn có thể emit event hoặc chuyển hướng trang
  // Ví dụ: emit('combo-selected', selectedItems)
  // Hoặc: router.push('/payment')

  alert(
    `Đã chọn ${totalItems.value} combo với tổng tiền ${formatCurrency(
      totalPrice.value
    )}`
  );
}
</script>

<style scoped>
.combo-selection-page.dark-mode {
  min-height: 100vh;
  background: linear-gradient(135deg, #18191a 0%, #232526 100%);
  padding: 40px 16px;
  display: flex;
  justify-content: center;
  align-items: flex-start;
}

.combo-container {
  max-width: 1200px;
  width: 100%;
  text-align: center;
}

.combo-title {
  font-size: 40px;
  font-weight: 900;
  color: #48dbfb;
  margin-bottom: 12px;
  letter-spacing: 1px;
}

.combo-subtitle {
  font-size: 18px;
  color: #b2bec3;
  margin-bottom: 40px;
  font-weight: 500;
}

.combo-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
  gap: 24px;
  margin-bottom: 40px;
}

.combo-card.dark-box {
  background: linear-gradient(135deg, #232526 0%, #1c1c1c 100%);
  border-radius: 18px;
  box-shadow: 0 4px 32px rgba(72, 219, 251, 0.1),
    0 1.5px 8px rgba(44, 62, 80, 0.18);
  padding: 0;
  overflow: hidden;
  transition: transform 0.3s, box-shadow 0.3s;
  display: flex;
  flex-direction: column;
}

.combo-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 40px rgba(72, 219, 251, 0.15),
    0 2px 12px rgba(44, 62, 80, 0.25);
}

.combo-image {
  width: 100%;
  height: 180px;
  overflow: hidden;
}

.combo-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.3s;
}

.combo-card:hover .combo-img {
  transform: scale(1.05);
}

.combo-content {
  padding: 24px;
  flex-grow: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.combo-name {
  font-size: 22px;
  font-weight: 800;
  color: #feca57;
  margin-bottom: 12px;
  letter-spacing: 0.5px;
}

.combo-description {
  font-size: 15px;
  color: #b2bec3;
  margin-bottom: 16px;
  line-height: 1.5;
  flex-grow: 1;
}

.combo-price {
  font-size: 20px;
  font-weight: 700;
  color: #48dbfb;
  margin-bottom: 20px;
}

.quantity-controls {
  display: flex;
  align-items: center;
  gap: 16px;
  margin-top: auto;
}

.quantity-btn {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: 2px solid #48dbfb;
  background: transparent;
  color: #48dbfb;
  font-size: 18px;
  font-weight: 700;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s;
}

.quantity-btn:hover:not(:disabled) {
  background: #48dbfb;
  color: #232526;
}

.quantity-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
  border-color: #b2bec3;
  color: #b2bec3;
}

.quantity-display {
  font-size: 18px;
  font-weight: 700;
  color: #fff;
  min-width: 30px;
  text-align: center;
}

.selected-summary {
  background: linear-gradient(135deg, #232526 0%, #1c1c1c 100%);
  border-radius: 18px;
  padding: 24px;
  box-shadow: 0 4px 32px rgba(72, 219, 251, 0.1);
  border: 1px solid rgba(72, 219, 251, 0.2);
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 16px;
}

.summary-content {
  display: flex;
  flex-direction: column;
  gap: 8px;
  text-align: left;
}

.total-items {
  font-size: 16px;
  color: #b2bec3;
  font-weight: 600;
}

.total-price {
  font-size: 20px;
  font-weight: 800;
  color: #feca57;
}

.btn-continue {
  background: linear-gradient(135deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
  border: none;
  border-radius: 12px;
  padding: 14px 32px;
  font-size: 16px;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.3s;
  box-shadow: 0 2px 8px rgba(72, 219, 251, 0.15);
}

.btn-continue:hover {
  background: linear-gradient(135deg, #667eea 0%, #48dbfb 100%);
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(72, 219, 251, 0.25);
}

/* Responsive */
@media (max-width: 768px) {
  .combo-grid {
    grid-template-columns: 1fr;
    gap: 20px;
  }

  .combo-title {
    font-size: 32px;
  }

  .selected-summary {
    flex-direction: column;
    text-align: center;
  }

  .summary-content {
    text-align: center;
  }
}

@media (max-width: 480px) {
  .combo-container {
    padding: 0 8px;
  }

  .combo-grid {
    grid-template-columns: 1fr;
  }

  .combo-card.dark-box {
    margin: 0 4px;
  }
}
</style>
