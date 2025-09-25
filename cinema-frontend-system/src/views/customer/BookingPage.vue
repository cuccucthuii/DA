<template>
  <Header />
  <div class="booking-bg" :style="backgroundStyle">
    <div class="booking-page dark-mode">
      <h1 class="booking-title">🎟️ Đặt vé online</h1>
      <!-- Stepper -->
      <div class="stepper">
        <div :class="['step', step >= 2 ? 'active' : '']"><span class="step-icon">①</span> Chọn ghế</div>
        <div :class="['step', step >= 3 ? 'active' : '']"><span class="step-icon">②</span> Thông tin</div>
      </div>
      <!-- Step 1: Chọn phim, rạp, ngày (bỏ suất chiếu) -->
      <section class="booking-step dark-box" v-show="step === 1">
        <div class="step-header"><span class="step-number">1</span> Chọn phim, rạp, ngày</div>
        <form class="booking-form" @submit.prevent>
          <div class="form-group">
            <label>Phim</label>
            <template v-if="isMovieLocked">
              <div class="locked-movie-name">{{ selectedMovie?.tenPhim || selectedMovie?.title || '...' }}</div>
            </template>
            <template v-else>
              <select v-model="form.movie" required>
                <option value="" disabled>Chọn phim</option>
                <option v-for="movie in movies" :key="movie.id || movie.idPhim" :value="movie.id || movie.idPhim">{{
                  movie.title || movie.tenPhim }}</option>
              </select>
            </template>
          </div>
          <div class="form-group">
            <label>Rạp</label>
            <select v-model="form.branch" required>
              <option value="" disabled>Chọn rạp</option>
              <option v-for="branch in branches" :key="branch.id" :value="branch.id">{{ branch.name }}</option>
            </select>
          </div>
          <div class="form-group">
            <label>Ngày</label>
            <input type="date" v-model="form.date" required />
          </div>
          <div class="form-group">
            <label>Chọn suất chiếu</label>
            <button type="button" class="btn-showtime-selector" @click="goToShowtimesPage"
              :disabled="!canGoToShowtimes">
              📅 Xem lịch chiếu và chọn suất
            </button>
          </div>
        </form>
      </section>

      <!-- Step 2: Sơ đồ ghế -->
      <section class="booking-step dark-box" v-show="step === 2">
        <div class="step-header">
          <span class="step-number">2</span> Chọn ghế
          <div class="countdown" v-if="step === 2">
            <span class="timer-icon">⏰</span>
            <span :class="{ 'timer-warning': countdown <= 60 }">{{ countdownDisplay }}</span>
          </div>
        </div>

        <!-- Thông tin phòng chiếu -->
        <div class="room-info" v-if="seatLayout.roomInfo">
          <div class="room-details">
            <span class="room-label">Phòng:</span>
            <span class="room-value">{{ seatLayout.roomInfo.tenRapChieu || 'Phòng chiếu' }}</span>
            <span class="room-label">Diện tích:</span>
            <span class="room-value">{{ seatLayout.roomInfo.dienTichPhong }}m²</span>
          </div>
        </div>
        <div class="seat-map">
          <div class="screen">Màn hình</div>
          <div v-if="isLoadingSeats" class="loading-seats">
            <div class="loading-spinner"></div>
            <p>Đang tải sơ đồ ghế...</p>
          </div>
          <div v-else class="seats">
            <div v-for="row in uniqueRows" :key="row" class="seat-row">
              <span class="row-label">{{ row }}</span>
              <button v-for="seat in getSeatsInRow(row)" :key="seat.idGheNgoi" :class="getSeatClass(seat)"
                @click="toggleSeat(seat)" :disabled="isSeatDisabled(seat)" :value="seat.idGheNgoi">
                {{ seat.viTriGhe }}
              </button>
            </div>
          </div>
          <div class="seat-legend">
            <span class="seat seat-normal seat-available"></span> Ghế thường ({{ formatCurrency(50000) }})
            <span class="seat seat-vip seat-available"></span> Ghế VIP ({{ formatCurrency(80000) }})
            <span class="seat seat-couple seat-available"></span> Ghế đôi ({{ formatCurrency(120000) }})
            <span class="seat seat-booked"></span> Đã đặt
            <!-- <span class="seat seat-occupied"></span> Đang sử dụng -->
            <span class="seat seat-selected"></span> Ghế bạn chọn
          </div>
        </div>
        <div class="step-actions">
          <button class="btn-back" type="button" @click="goToStep(1)">&larr; Quay lại</button>
          <button class="btn-next" type="button" :disabled="!selectedSeats.length" @click="goToStep(3)">Tiếp tục
            &rarr;</button>
        </div>
      </section>

      <section v-show="step === 3">
        <SelectFood @combo-selected="handleComboSelected" />
      </section>

      <!-- Step 3: Thông tin vé & khách hàng -->
      <section class="booking-step dark-box" v-show="step === 4">
        <div class="step-header"><span class="step-number">5</span> Thông tin vé & khách hàng</div>
        <div class="ticket-info">
          <div>Phim: <b>{{ SuatChieu?.tenPhim || 'Nhà bà nữ' }}</b></div>
          <div>Rạp chiếu: <b>{{ seatLayout?.roomInfo?.tenRapChieu }}</b></div>
          <div>Phòng: <b>{{ SuatChieu?.tenPhongChieu }}</b></div>
          <div>Suất: <b>{{ SuatChieu.thoiGianBatDau }} {{ SuatChieu.thoiGianKetThuc }}</b></div>
          <div>Ghế: <b>{{ selectedSeatPositions.join(', ') }}</b></div>
          <div>Tổng tiền ghế: <b>{{ formatCurrency(totalPriceSeats) }}</b></div>
          <div v-for="item in selectedCombos" :key="item.name">
            {{ item.name }} x {{ item.quantity }} = {{ formatCurrency(item.quantity * item.price) }}
          </div>

          <div>Tổng tiền hóa đơn: <b>{{ formatCurrency(totalPriceSeats + totalPriceCombos) }}</b></div>
        </div>
        <form class="customer-form" @submit.prevent="submitBooking">
          <select v-model="selectVoucherId" class="">
            <option disabled value="">-- Chọn voucher --</option>
            <option v-for="voucher in listVoucher" :key="voucher.idVoucher" :value="voucher.idVoucher">
             {{ voucher.tenVoucher }} - giảm giá: {{ voucher.phanTramGiam }}%
            </option>
          </select>
          <!-- <input v-model="customer.name" required placeholder="Họ tên khách hàng" />
          <input v-model="customer.phone" required placeholder="Số điện thoại" />
          <input v-model="customer.email" required placeholder="Email" /> -->


          <div class="step-actions">
            <button class="btn-back" type="button" @click="goToStep(2)">&larr; Quay lại</button>
            <button class="btn-primary" type="submit">Xác nhận đặt vé</button>
          </div>
        </form>
      </section>

      <!-- Toast -->
      <transition name="toast-fade">
        <div v-if="toast.show" :class="['toast', toast.type]">
          {{ toast.message }}
        </div>
      </transition>
    </div>
  </div>
  <HomeFooter />
  <!-- Payment Modal -->
  <PaymentModal :show="showPaymentModal" :suatchieu="SuatChieu" :selected-seats="selectedSeats" :selected-voucherid="selectVoucherId" :selected-combos="selectedCombos" :total-amount="totalPriceSeats + totalPriceCombos" 
    @close="showPaymentModal = false" @payment-success="handlePaymentSuccess" />
</template>

<script setup>
import { ref, computed, watch, onUnmounted } from 'vue'
import { fetchMovies } from '@/services/movieService'
import { fetchSchedules } from '@/services/scheduleService'
import { getSeatLayout, calculateTotal, holdSeats, confirmSeatSelection, getBookedSeats, getRoomInfo, calculateSeatLayout } from '@/services/seatLayoutService'
import { useRoute, useRouter } from 'vue-router'
import Header from '@/components/Header.vue'
import SelectFood from '@/components/SelectFood.vue'
import HomeFooter from '@/components/HomeFooter.vue'
import PaymentModal from '@/components/PaymentModal.vue'
import axios from '../../services/api'

const route = useRoute()
const router = useRouter()
const form = ref({ movie: '', branch: '', date: '', time: '' })

// Lấy danh sách phim từ backend
const allMovies = ref([])
const movies = ref([])
async function loadMovies() {
  try {
    const res = await fetchMovies()
    allMovies.value = res.data.data || res.data || []
    filterMoviesByBranch()
  } catch (e) {
    allMovies.value = []
    movies.value = []
  }
}
loadMovies()

function filterMoviesByBranch() {
  if (!form.value.branch) {
    movies.value = allMovies.value
    return
  }
  const branchSchedules = schedules.value.filter(sch => sch.branchId == form.value.branch || sch.rapChieuId == form.value.branch)
  const movieIds = [...new Set(branchSchedules.map(sch => sch.movieId || sch.phimId))]
  movies.value = allMovies.value.filter(m => movieIds.includes(m.id) || movieIds.includes(m.idPhim))
}

watch(() => form.value.branch, () => {
  filterMoviesByBranch()
  if (form.value.movie && !movies.value.find(m => m.id === form.value.movie || m.idPhim === form.value.movie)) {
    form.value.movie = ''
  }
})

const schedules = ref([])
async function loadSchedules() {
  try {
    const res = await fetchSchedules()
    schedules.value = res.data.data || res.data || []
  } catch (e) {
    schedules.value = []
  }
}
loadSchedules()

const branches = [
  { id: 1, name: 'Cinema Center Hà Nội' },
  { id: 2, name: 'Cinema Center Sài Gòn' },
]

// Disable select phim nếu có movieId trên query
const isMovieLocked = computed(() => !!route.query.movieId)

// Stepper
const step = ref(1)

if (route.query.step) {
  const stepFromQuery = parseInt(route.query.step)
  if (stepFromQuery >= 1 && stepFromQuery <= 3) {
    step.value = stepFromQuery
  }
}

function goToStep(n) {
  if (n === 2) {
    router.push('/showtimes')
  }
  if (n === 3 && !selectedSeats.value.length) return
  step.value = n
  if (n === 2) startCountdown()
  else stopCountdown()
}

function goToShowtimesPage() {
  if (!canGoToShowtimes.value) {
    showToast('⚠️ Vui lòng chọn đủ phim, rạp và ngày!', 'error')
    return
  }

  router.push({
    path: '/showtimes',
    query: {
      movieId: form.value.movie,
      cinemaId: form.value.branch,
      date: form.value.date
    }
  })
}

// Dữ liệu ghế từ JSON
const SuatChieu = ref({});
const seats = ref([])
const selectedSeats = ref([])
const listVoucher = ref([])
const selectVoucherId = ref('');
const selectedCombos = ref([])
const seatLayout = ref({ roomInfo: null })
const isLoadingSeats = ref(false)
const showPaymentModal = ref(false)

// Computed properties cho ghế
const uniqueRows = computed(() => {
  if (!seats.value.length) return []
  const rows = [...new Set(seats.value.map(seat => seat.hangGhe))]
  return rows.sort()
})

const selectedSeatPositions = computed(() => {
  return selectedSeats.value.map(seatId => {
    const seat = seats.value.find(s => s.idGheNgoi === seatId)
    return seat ? seat.viTriGhe : seatId
  })
})

const totalPriceSeats = computed(() => {
  return selectedSeats.value.reduce((total, seatId) => {
    const seat = seats.value.find(s => s.idGheNgoi === seatId)
    return total + (seat ? seat.giaGhe : 0)
  }, 0)
})

const totalPriceCombos = computed(() => {
  return selectedCombos.value.reduce((total, combo) => {
    return total + combo.quantity * combo.price
  }, 0)
})

const canSelectSeats = computed(() => form.value.movie && form.value.branch && form.value.date && form.value.time)
const canGoToShowtimes = computed(() => form.value.movie && form.value.branch && form.value.date)

// Methods cho ghế
function getSeatsInRow(row) {
  return seats.value
    .filter(seat => seat.hangGhe === row)
    .sort((a, b) => parseInt(a.soGhe) - parseInt(b.soGhe))
}

function getSeatClass(seat) {
  const baseClass = 'seat'
  const classes = [baseClass]

  // Thêm class theo loại ghế
  if (seat.loaiGhe === 'VIP') {
    classes.push('seat-vip')
  } else if (seat.loaiGhe === 'GheDoi') {
    classes.push('seat-couple')
  } else {
    classes.push('seat-normal')
  }

  // Thêm class theo trạng thái
  if (seat.trangThai === 'DANG_SU_DUNG') {
    classes.push('seat-booked')
  } else if (selectedSeats.value.includes(seat.idGheNgoi)) {
    classes.push('seat-selected')
  } else {
    classes.push('seat-available')
  }

  return classes.join(' ')
}

function isSeatDisabled(seat) {
  return seat.trangThai === 'DANG_SU_DUNG' || seat.trangThai === 'DA_DAT'
}

function toggleSeat(seat) {
  if (!isSeatDisabled(seat)) {
    const index = selectedSeats.value.indexOf(seat.idGheNgoi)
    if (index > -1) {
      selectedSeats.value.splice(index, 1)
      showToast(`✅ Đã bỏ chọn ghế ${seat.viTriGhe}`, 'info')
    } else {
      selectedSeats.value.push(seat.idGheNgoi)
      showToast(`✅ Đã chọn ghế ${seat.viTriGhe} - ${formatCurrency(seat.giaGhe)}`, 'success')
    }
  }
}

async function loadVoucher() {
  const res = await axios.get('api/vouchers/active')

  listVoucher.value = res.data;
}
// Load sơ đồ ghế từ API
async function loadSeatLayout() {
  if (!route.query.scheduleId) {
    showToast('⚠️ Không tìm thấy thông tin lịch chiếu!', 'error')
    return
  }

  isLoadingSeats.value = true
  try {
    const infoSuatChieu = await axios.get('/api/suat-chieu/' + route.query.scheduleId)
    SuatChieu.value = infoSuatChieu.data;
    const roomInfo = await getRoomInfo(infoSuatChieu.data.idPhongChieu)

    const seatsData = await axios.get('/api/ghengoi/phongchieu/' + infoSuatChieu.data.idPhongChieu)

    seats.value = seatsData.data
    seatLayout.value = {
      seatPrice: roomInfo.seatPrice || 75000,
      showTimeId: route.query.scheduleId,
      roomInfo: roomInfo
    }

    showToast('✅ Đã tải sơ đồ ghế thực tế', 'success')

  } catch (error) {
    console.error('Error loading seat layout:', error)

    // Fallback data - sử dụng dữ liệu mẫu từ JSON
    seats.value = [
      {
        "idGheNgoi": 1,
        "hangGhe": "A",
        "soGhe": "1",
        "idPhongChieu": 1,
        "tenPhongChieu": "Phòng 1",
        "viTriGhe": "A1",
        "giaGhe": 50000.00,
        "trangThai": "CON_TRONG",
        "loaiGhe": "Thuong"
      },
      {
        "idGheNgoi": 73,
        "hangGhe": "A",
        "soGhe": "10",
        "idPhongChieu": 1,
        "tenPhongChieu": "Phòng 1",
        "viTriGhe": "A10",
        "giaGhe": 50000.00,
        "trangThai": "CON_TRONG",
        "loaiGhe": "Thuong"
      },
      {
        "idGheNgoi": 9,
        "hangGhe": "A",
        "soGhe": "2",
        "idPhongChieu": 1,
        "tenPhongChieu": "Phòng 1",
        "viTriGhe": "A2",
        "giaGhe": 50000.00,
        "trangThai": "DA_DAT",
        "loaiGhe": "Thuong"
      },
      {
        "idGheNgoi": 17,
        "hangGhe": "A",
        "soGhe": "3",
        "idPhongChieu": 1,
        "tenPhongChieu": "Phòng 1",
        "viTriGhe": "A3",
        "giaGhe": 80000.00,
        "trangThai": "CON_TRONG",
        "loaiGhe": "VIP"
      },
      {
        "idGheNgoi": 25,
        "hangGhe": "A",
        "soGhe": "4",
        "idPhongChieu": 1,
        "tenPhongChieu": "Phòng 1",
        "viTriGhe": "A4",
        "giaGhe": 80000.00,
        "trangThai": "DANG_SU_DUNG",
        "loaiGhe": "VIP"
      }
      // Thêm tất cả dữ liệu ghế còn lại từ JSON của bạn ở đây
    ]

    seatLayout.value = {
      roomInfo: { tenRapChieu: 'Phòng 1', dienTichPhong: 200 },
      showTimeId: route.query.scheduleId
    }

    showToast('⚠️ Sử dụng dữ liệu mẫu (API chưa khả dụng)', 'warning')
  } finally {
    isLoadingSeats.value = false
  }
}

function handleComboSelected(selectedItems) {
  selectedCombos.value = selectedItems;
  goToStep(4);
  loadVoucher();
}
// Countdown chọn ghế
const COUNTDOWN_SECONDS = 600 // 10 phút
const countdown = ref(COUNTDOWN_SECONDS)
let countdownInterval = null

const countdownDisplay = computed(() => {
  const min = Math.floor(countdown.value / 60).toString().padStart(2, '0')
  const sec = (countdown.value % 60).toString().padStart(2, '0')
  return `${min}:${sec}`
})

function startCountdown() {
  stopCountdown()
  countdown.value = COUNTDOWN_SECONDS
  countdownInterval = setInterval(() => {
    if (countdown.value > 0) countdown.value--
    if (countdown.value === 0) {
      stopCountdown()
      showToast('⏰ Hết thời gian giữ ghế, vui lòng chọn lại!', 'error')
      selectedSeats.value = []
      goToStep(1)
    }
  }, 1000)
}

function stopCountdown() {
  if (countdownInterval) clearInterval(countdownInterval)
  countdownInterval = null
}

onUnmounted(stopCountdown)

// Thông tin vé & khách hàng
const selectedMovie = computed(() => {
  const movieId = form.value.movie
  return allMovies.value.find(m => String(m.id) === String(movieId) || String(m.idPhim) === String(movieId))
})

const selectedBranch = computed(() => branches.find(b => b.id === form.value.branch))
const customer = ref({ name: '', phone: '', email: '' })

// Toast
const toast = ref({ show: false, message: '', type: '' })
let toastTimeout = null

function showToast(message, type = 'success') {
  toast.value = { show: true, message, type }
  if (toastTimeout) clearTimeout(toastTimeout)
  toastTimeout = setTimeout(() => (toast.value.show = false), 3000)
}

function formatCurrency(amount) {
  return amount.toLocaleString('vi-VN') + ' ₫'
}

// Giữ ghế và đặt vé
const seatHoldId = ref(null)

async function holdSelectedSeats() {
  if (selectedSeats.value.length === 0) {
    showToast('⚠️ Vui lòng chọn ít nhất 1 ghế!', 'error')
    return false
  }

  try {
    const holdData = {
      showTimeId: route.query.scheduleId,
      selectedSeats: selectedSeats.value,
      customerInfo: customer.value
    }

    const result = await holdSeats(holdData)
    seatHoldId.value = result.holdId
    showToast('✅ Đã giữ ghế thành công!', 'success')
    return true
  } catch (error) {
    console.error('Error holding seats:', error)
    seatHoldId.value = `HOLD_${Date.now()}`
    showToast('⚠️ Giữ ghế (chế độ demo)', 'warning')
    return true
  }
}

async function submitBooking() {
  // if (!customer.value.name || !customer.value.phone || !customer.value.email) {
  //   showToast('⚠️ Vui lòng nhập đủ thông tin!', 'error')
  //   return
  // }

  if (selectedSeats.value.length === 0) {
    showToast('⚠️ Vui lòng chọn ít nhất 1 ghế!', 'error')
    return
  }

  // const holdSuccess = await holdSelectedSeats()
  // if (!holdSuccess) return

  showPaymentModal.value = true
}

async function handlePaymentSuccess(paymentData) {
  try {
    const confirmationData = {
      holdId: seatHoldId.value,
      paymentInfo: {
        method: paymentData.method,
        amount: paymentData.amount,
        transactionId: `TXN_${Date.now()}`
      }
    }

    await confirmSeatSelection(confirmationData)
    showToast('🎉 Đặt vé thành công!', 'success')

    // Reset form
    form.value = { movie: '', branch: '', date: '', time: '' }
    selectedSeats.value = []
    customer.value = { name: '', phone: '', email: '' }
    seatHoldId.value = null

    goToStep(1)
  } catch (error) {
    console.error('Error confirming booking:', error)
    showToast('🎉 Đặt vé thành công! (chế độ demo)', 'success')

    // Reset form
    form.value = { movie: '', branch: '', date: '', time: '' }
    selectedSeats.value = []
    customer.value = { name: '', phone: '', email: '' }
    seatHoldId.value = null

    goToStep(1)
  }
}

const backgroundStyle = computed(() => {
  if (isMovieLocked.value && selectedMovie.value && (selectedMovie.value.posterUrl || selectedMovie.value.bannerUrl)) {
    const url = selectedMovie.value.bannerUrl || selectedMovie.value.posterUrl
    const fullUrl = url?.startsWith('http') ? url : `http://localhost:${url}`
    return {
      backgroundImage: `linear-gradient(rgba(24,25,26,0.92), rgba(35,37,38,0.96)), url('${fullUrl}')`,
      backgroundSize: 'cover',
      backgroundPosition: 'center',
      backgroundRepeat: 'no-repeat',
      minHeight: '100vh',
      width: '100%',
      position: 'relative',
      zIndex: 0
    }
  }
  return {
    background: 'linear-gradient(135deg, #18191a 0%, #232526 100%)',
    minHeight: '100vh',
    width: '100%',
    position: 'relative',
    zIndex: 0
  }
})

// Watch cho các query parameters
watch([
  () => allMovies.value,
  () => route.query.movieId
], ([moviesArr, movieId]) => {
  if (movieId && moviesArr.length) {
    const found = moviesArr.find(m => String(m.id) === String(movieId) || String(m.idPhim) === String(movieId))
    if (found) {
      form.value.movie = String(found.id ?? found.idPhim)
    }
  }
}, { immediate: true })

watch([
  () => route.query.cinemaId,
  () => route.query.date,
  () => route.query.time
], ([cinemaId, date, time]) => {
  if (cinemaId) form.value.branch = String(cinemaId)
  if (date) form.value.date = String(date)
  if (time) form.value.time = String(time)
}, { immediate: true })

watch(() => route.query.scheduleId, (scheduleId) => {
  if (scheduleId && step.value === 2) {
    loadSeatLayout()
  }
}, { immediate: true })

watch(() => step.value, (newStep) => {
  if (newStep === 2 && route.query.scheduleId) {
    loadSeatLayout()
  }
})
</script>

<style scoped>
.booking-bg {
  min-height: 100vh;
  width: 100vw;
  position: relative;
  overflow-x: hidden;
}

.booking-page.dark-mode {
  max-width: 1200px;
  margin: 0 auto;
  padding: 40px 16px 80px 16px;
  background: rgba(24, 25, 26, 0.92);
  min-height: 100vh;
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  color: #fff;
  border-radius: 32px;
  box-shadow: 0 8px 48px 0 #48dbfb33, 0 1.5px 8px #23252655;
  position: relative;
  z-index: 1;
}

.booking-title {
  font-size: 40px;
  font-weight: 900;
  color: #48dbfb;
  text-align: center;
  margin-bottom: 36px;
  letter-spacing: 2px;
  text-shadow: 0 2px 16px #232526;
}

.stepper {
  display: flex;
  justify-content: center;
  gap: 32px;
  margin-bottom: 32px;
}

.step {
  font-size: 20px;
  font-weight: 700;
  color: #b2bec3;
  padding: 10px 28px;
  border-radius: 20px;
  background: #232526cc;
  box-shadow: 0 2px 8px #48dbfb22;
  transition: background 0.2s, color 0.2s;
  display: flex;
  align-items: center;
  gap: 10px;
}
select {
  padding: 8px 12px;           /* Khoảng cách trong */
  border: 1px solid #ccc;      /* Viền xám nhạt */
  border-radius: 6px;          /* Bo góc */
  background-color: #fff;      /* Nền trắng */
  font-size: 14px;             /* Cỡ chữ */
  color: #333;                 /* Màu chữ */
  outline: none;               /* Bỏ viền xanh khi focus */
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
  appearance: none;            /* Ẩn style mặc định trình duyệt */
}

/* Hiệu ứng khi hover */
select:hover {
  border-color: #888;
}

/* Hiệu ứng khi focus */
select:focus {
  border-color: #007bff;
  box-shadow: 0 0 3px rgba(0, 123, 255, 0.5);
}

.step.active {
  background: linear-gradient(90deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
  box-shadow: 0 4px 16px #48dbfb55;
}

.step-icon {
  font-size: 22px;
  margin-right: 6px;
}

.dark-box {
  background: linear-gradient(135deg, #232526 0%, #1c1c1c 100%);
  border-radius: 18px;
  box-shadow: 0 4px 32px rgba(72, 219, 251, 0.10), 0 1.5px 8px rgba(44, 62, 80, 0.18);
  padding: 36px 36px 28px 36px;
  margin-bottom: 36px;
  position: relative;
}

.step-header {
  font-size: 22px;
  font-weight: 800;
  color: #feca57;
  margin-bottom: 22px;
  display: flex;
  align-items: center;
  gap: 12px;
  letter-spacing: 1px;
  justify-content: space-between;
}

.room-info {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  padding: 15px;
  margin-bottom: 20px;
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.room-details {
  display: flex;
  flex-wrap: wrap;
  gap: 15px;
  align-items: center;
}

.room-label {
  font-weight: 600;
  color: #64b5f6;
  font-size: 14px;
}

.room-value {
  color: #fff;
  font-weight: 500;
  font-size: 14px;
}

.step-number {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
  font-size: 1.2em;
  font-weight: 900;
  border-radius: 50%;
  width: 36px;
  height: 36px;
  margin-right: 8px;
  box-shadow: 0 2px 8px rgba(72, 219, 251, 0.15);
}

.countdown {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 20px;
  font-weight: 700;
  color: #48dbfb;
  background: #18191a;
  border-radius: 10px;
  padding: 6px 18px;
  box-shadow: 0 2px 8px #48dbfb22;
}

.timer-icon {
  font-size: 22px;
}

.timer-warning {
  color: #ff7675;
}

.booking-form {
  display: flex;
  gap: 24px;
  flex-wrap: wrap;
  align-items: flex-end;
  margin-bottom: 8px;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 6px;
  min-width: 180px;
}

.form-group label {
  font-size: 15px;
  color: #b2bec3;
  font-weight: 600;
  margin-bottom: 2px;
}

.booking-form select,
.booking-form input[type="date"] {
  padding: 12px 16px;
  border-radius: 10px;
  border: 2px solid #232526;
  font-size: 15px;
  background: #18191a;
  color: #fff;
  min-width: 160px;
  transition: border 0.2s, background 0.2s;
  box-shadow: 0 2px 8px rgba(72, 219, 251, 0.08);
}

.booking-form select:focus,
.booking-form input[type="date"]:focus {
  border-color: #48dbfb;
  outline: none;
  background: #232526;
}

.booking-form option {
  background: #232526;
  color: #fff;
}

.btn-next,
.btn-back,
.btn-showtime-selector {
  padding: 12px 32px;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 700;
  border: none;
  background: linear-gradient(90deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
  margin-top: 18px;
  margin-right: 12px;
  box-shadow: 0 2px 8px #48dbfb22;
  cursor: pointer;
  transition: background 0.2s, color 0.2s, transform 0.2s;
}

.btn-back {
  background: #232526;
  color: #48dbfb;
  border: 2px solid #48dbfb;
  margin-right: 0;
}

.btn-showtime-selector {
  background: linear-gradient(90deg, #feca57 0%, #ff9ff3 100%);
  color: #18191a;
  box-shadow: 0 2px 8px #feca5722;
  width: 100%;
  margin-right: 0;
  text-transform: none;
  letter-spacing: 0.5px;
}

.btn-next:disabled {
  background: #b2bec3;
  color: #fff;
  cursor: not-allowed;
}

.step-actions {
  display: flex;
  gap: 18px;
  margin-top: 18px;
}

/* Sơ đồ ghế */
.seat-map {
  margin-top: 12px;
  text-align: center;
}

.loading-seats {
  padding: 40px 20px;
  color: #48dbfb;
}

.loading-seats .loading-spinner {
  width: 40px;
  height: 40px;
  border: 4px solid #48dbfb33;
  border-top: 4px solid #48dbfb;
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin: 0 auto 20px;
}

@keyframes spin {
  0% {
    transform: rotate(0deg);
  }

  100% {
    transform: rotate(360deg);
  }
}

.screen {
  background: linear-gradient(90deg, #feca57 0%, #ff7675 100%);
  color: #232526;
  border-radius: 12px;
  padding: 12px 0;
  margin-bottom: 22px;
  font-weight: 900;
  font-size: 18px;
  letter-spacing: 1px;
  box-shadow: 0 2px 16px #feca57aa;
}

.seats {
  display: flex;
  flex-direction: column;
  gap: 8px;
  align-items: center;
  margin-bottom: 18px;
}

.seat-row {
  display: flex;
  align-items: center;
  gap: 6px;
}

.row-label {
  font-weight: 700;
  color: #48dbfb;
  margin-right: 10px;
  width: 25px;
  text-align: center;
}

.seat {
  width: 35px;
  height: 35px;
  border-radius: 8px;
  border: none;
  font-size: 10px;
  font-weight: 700;
  margin: 0 2px;
  cursor: pointer;
  transition: all 0.3s ease;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* Ghế thường */
.seat-normal.seat-available {
  background: #4CAF50;
  color: white;
  box-shadow: 0 2px 8px rgba(76, 175, 80, 0.3);
}

.seat-normal.seat-selected {
  background: #2196F3;
  color: white;
  box-shadow: 0 2px 12px rgba(33, 150, 243, 0.5);
  transform: scale(1.1);
}

/* Ghế VIP */
.seat-vip.seat-available {
  background: #FF9800;
  color: white;
  box-shadow: 0 2px 8px rgba(255, 152, 0, 0.3);
}

.seat-vip.seat-selected {
  background: #FF5722;
  color: white;
  box-shadow: 0 2px 12px rgba(255, 87, 34, 0.5);
  transform: scale(1.1);
}

/* Ghế đôi */
.seat-couple.seat-available {
  background: #E91E63;
  color: white;
  width: 45px;
  box-shadow: 0 2px 8px rgba(233, 30, 99, 0.3);
}

.seat-couple.seat-selected {
  background: #9C27B0;
  color: white;
  width: 45px;
  box-shadow: 0 2px 12px rgba(156, 39, 176, 0.5);
  transform: scale(1.1);
}

/* Ghế đã đặt */
.seat-booked {
  background: #757575;
  color: #bbb;
  cursor: not-allowed;
  opacity: 0.7;
}

/* Ghế đang sử dụng */
.seat-occupied {
  background: #f44336;
  color: white;
  cursor: not-allowed;
  opacity: 0.8;
}

.seat:disabled {
  cursor: not-allowed;
}

.seat:not(:disabled):hover {
  transform: scale(1.08);
}

.seat-legend {
  display: flex;
  gap: 15px;
  justify-content: center;
  align-items: center;
  margin-top: 20px;
  font-size: 14px;
  color: #b2bec3;
  flex-wrap: wrap;
}

.seat-legend .seat {
  width: 25px;
  height: 25px;
  margin: 0 6px 0 0;
  font-size: 8px;
}

.ticket-info {
  margin-bottom: 18px;
  font-size: 16px;
  color: #fff;
  background: #232526;
  border-radius: 12px;
  padding: 18px 24px;
  box-shadow: 0 2px 8px #48dbfb22;
  line-height: 1.6;
}

.ticket-info div {
  margin-bottom: 8px;
}

.customer-form {
  display: flex;
  flex-direction: column;
  gap: 16px;
  margin-top: 8px;
}

.customer-form input {
  padding: 12px 16px;
  border-radius: 10px;
  border: 2px solid #232526;
  font-size: 15px;
  background: #18191a;
  color: #fff;
  transition: border 0.2s, background 0.2s;
  box-shadow: 0 2px 8px rgba(72, 219, 251, 0.08);
}

.customer-form input:focus {
  border-color: #48dbfb;
  outline: none;
  background: #232526;
}

.btn-primary {
  background: linear-gradient(90deg, #48dbfb 0%, #667eea 100%);
  color: #fff;
  border: none;
  border-radius: 12px;
  font-weight: 700;
  padding: 14px 0;
  font-size: 17px;
  margin-top: 8px;
  box-shadow: 0 2px 8px #48dbfb22;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-primary:hover {
  background: linear-gradient(90deg, #667eea 0%, #48dbfb 100%);
  transform: translateY(-2px);
}

.toast {
  position: fixed;
  top: 24px;
  right: 32px;
  background: #232526;
  color: #fff;
  padding: 16px 32px;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 700;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  z-index: 9999;
  max-width: 400px;
}

.toast.success {
  background: #27ae60;
  color: #fff;
}

.toast.error {
  background: #e74c3c;
  color: #fff;
}

.toast.warning {
  background: #f39c12;
  color: #fff;
}

.toast.info {
  background: #3498db;
  color: #fff;
}

.toast-fade-enter-active,
.toast-fade-leave-active {
  transition: all 0.4s ease;
}

.toast-fade-enter-from,
.toast-fade-leave-to {
  opacity: 0;
  transform: translateX(100%);
}

.locked-movie-name {
  font-size: 18px;
  font-weight: 800;
  color: #48dbfb;
  background: #232526;
  border-radius: 10px;
  padding: 12px 18px;
  margin-top: 2px;
  margin-bottom: 2px;
  box-shadow: 0 2px 8px #48dbfb22;
  letter-spacing: 1px;
}

@media (max-width: 900px) {
  .booking-page.dark-mode {
    max-width: 100vw;
    padding: 16px 8px 60px 8px;
    border-radius: 0;
  }

  .dark-box {
    padding: 20px 16px;
    border-radius: 12px;
  }

  .stepper {
    gap: 16px;
    flex-direction: column;
    align-items: center;
  }

  .step {
    font-size: 16px;
    padding: 8px 20px;
  }

  .booking-form {
    gap: 12px;
    flex-direction: column;
  }

  .form-group {
    min-width: 100%;
  }

  .seat {
    width: 28px;
    height: 28px;
    font-size: 9px;
    margin: 0 1px;
  }

  .seat-couple {
    width: 36px;
  }

  .seat-legend {
    gap: 8px;
    font-size: 12px;
  }

  .seat-legend .seat {
    width: 20px;
    height: 20px;
    font-size: 7px;
  }

  .screen {
    font-size: 16px;
    padding: 10px 0;
  }

  .step-header {
    font-size: 18px;
    flex-direction: column;
    align-items: flex-start;
    gap: 8px;
  }

  .countdown {
    font-size: 16px;
    padding: 4px 12px;
  }

  .row-label {
    width: 20px;
    margin-right: 6px;
  }

  .toast {
    top: 16px;
    right: 16px;
    left: 16px;
    max-width: none;
    font-size: 14px;
    padding: 12px 20px;
  }
}
</style>