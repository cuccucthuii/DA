<template>
  <div class="combo-selection-page dark-mode">
    <div class="combo-container">
      <h1 class="combo-title">🍿 Chọn Combo Đồ Ăn</h1>
      <p class="combo-subtitle">Thưởng thức bữa tiệc điện ảnh trọn vẹn</p>

      <div class="combo-grid">
        <div
          v-for="combo in combos"
          :key="combo.idCombo"
          class="combo-card dark-box"
        >
          <div class="combo-image">
            <img :src="comboImage" :alt="combo.tenCombo" class="combo-img" />
          </div>

          <div class="combo-content">
            <h3 class="combo-name">{{ combo.tenCombo }}</h3>
            <p class="combo-description">{{ combo.moTa }}</p>
            <div class="combo-price">{{ formatCurrency(combo.giaCombo) }}</div>

            <div class="quantity-controls">
              <button
                class="quantity-btn"
                @click="decreaseQuantity(combo.idCombo)"
                :disabled="getQuantity(combo.idCombo) === 0"
              >
                -
              </button>
              <span class="quantity-display">{{ getQuantity(combo.idCombo) }}</span>
              <button class="quantity-btn" @click="increaseQuantity(combo.idCombo)">
                +
              </button>
            </div>
          </div>
        </div>
      </div>

      <div class="selected-summary" >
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
import { ref, computed, onMounted } from "vue";
import comboImage from "@/assets/img/combo.png";
import axios from '../services/api'

const emit = defineEmits(["combo-selected"]);

const combos = ref([]);

const selectedCombos = ref({});

onMounted(async () => {
  try {
    const res = await axios.get('/api/combos');
    combos.value = res.data.filter(c => c.trangThai === 'HOAT_DONG');
  } catch (err) {
    console.error(err);
  }
});

function increaseQuantity(comboId) {
  if (!selectedCombos.value[comboId]) {
    selectedCombos.value[comboId] = 0;
  }
  selectedCombos.value[comboId]++;
}

function decreaseQuantity(comboId) {
  if (selectedCombos.value[comboId] && selectedCombos.value[comboId] > 0) {
    selectedCombos.value[comboId]--;
  }
}

function getQuantity(comboId) {
  return selectedCombos.value[comboId] || 0;
}

const totalItems = computed(() => {
  return Object.values(selectedCombos.value).reduce((total, quantity) => {
    return total + quantity;
  }, 0);
});

const totalPrice = computed(() => {
  return combos.value.reduce((total, combo) => {
    const quantity = selectedCombos.value[combo.idCombo] || 0;
    return total + combo.giaCombo * quantity;
  }, 0);
});

function formatCurrency(amount) {
  return amount.toLocaleString("vi-VN") + " ₫";
}

function continueToPayment() {
  const selectedItems = combos.value
    .filter((combo) => selectedCombos.value[combo.idCombo] > 0)
    .map((combo) => ({
      id: combo.idCombo,
      quantity: selectedCombos.value[combo.idCombo],
      name: combo.tenCombo,
      price: combo.giaCombo,
    }));

    emit("combo-selected", selectedItems);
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
