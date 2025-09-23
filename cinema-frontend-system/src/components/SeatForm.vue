<template>
  <div class="seat-form">

    <!-- ID Phòng Chiếu -->
    <div class="form-group">
      <label for="idPhongChieu">Chọn phòng chiếu <span>*</span></label>
      <select id="idPhongChieu" v-model.number="form.idPhongChieu" required @change="onRoomChange">
        <option value="">-- Chọn phòng chiếu --</option>
        <option v-for="room in rooms" :key="room.idPhongChieu" :value="room.idPhongChieu">
          {{ room.idPhongChieu }} - {{ room.tenPhongChieu }} ({{ room.dienTichPhong }}m²)
        </option>
      </select>
    </div>

    <!-- Tên Phòng Chiếu -->
    <div class="form-group">
      <label for="tenPhongChieu">Tên phòng chiếu</label>
      <input id="tenPhongChieu" v-model="form.tenPhongChieu" type="text" required placeholder="Nhập tên phòng chiếu"
        readonly />
    </div>

    <!-- Vị trí ghế (chỉ hiển thị khi edit) -->
    <div v-if="isEdit" class="form-group">
      <label for="viTriGhe">Vị trí ghế</label>
      <input id="viTriGhe" v-model="form.viTriGhe" type="text" readonly />
    </div>

    <!-- Trạng thái ghế (chỉ cho phép chỉnh sửa khi edit) -->
    <div v-if="isEdit" class="form-group">
      <label for="trangThai">Trạng thái ghế <span>*</span></label>
      <select id="trangThai" v-model="form.trangThai" required>
        <option value="CON_TRONG">Còn trống</option>
        <option value="DA_DAT">Đã đặt</option>
        <option value="DANG_SU_DUNG">Đang sử dụng</option>
        <option value="KHONG_SU_DUNG">Không sử dụng</option>
      </select>
    </div>

    <!-- Thông tin phòng -->
    <div v-if="selectedRoom" class="room-info">
      <div class="info-card">
        <h4>📊 Thông tin phòng</h4>
        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">Diện tích:</span>
            <span class="info-value">{{ selectedRoom.dienTichPhong }}m²</span>
          </div>
          <div class="info-item">
            <span class="info-label">Số ghế tối đa:</span>
            <span class="info-value">{{ maxSeats }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">Ghế đã có:</span>
            <span class="info-value">{{ existingSeats }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">Ghế còn lại:</span>
            <span class="info-value">{{ remainingSeats }}</span>
          </div>
        </div>

        <!-- Auto Generate Seats Button -->
        <div v-if="remainingSeats > 0" class="auto-generate-section">
          <button type="button" class="btn btn-auto-generate" @click="autoGenerateSeats">
            <span class="btn-icon">🎯</span>
            Tự động tạo {{ remainingSeats }} ghế theo quy tắc chuẩn
          </button>
          <div v-if="calculateSeatDistribution" class="distribution-preview">
            <div class="preview-item">
              <span class="preview-label">Hàng A-D:</span>
              <span class="preview-value">{{ calculateSeatDistribution.normalSeats }} ghế thường</span>
            </div>
            <div class="preview-item">
              <span class="preview-label">Hàng E-L:</span>
              <span class="preview-value">{{ calculateSeatDistribution.vipSeats }} ghế VIP</span>
            </div>
            <div class="preview-item">
              <span class="preview-label">Hàng M-Z:</span>
              <span class="preview-value">{{ calculateSeatDistribution.couplePairs }} cặp ghế đôi</span>
            </div>
          </div>
          <p class="auto-generate-info">
            Tổng: {{ calculateSeatDistribution?.totalRows || 0 }} hàng, {{ calculateSeatDistribution?.seatsPerRow || 0
            }} ghế/hàng
            <br>
            <small>💡 Hệ thống sẽ tự động phân loại và ghép ghế đôi theo quy tắc chuẩn</small>
          </p>
        </div>
      </div>
    </div>


    <!-- Quy tắc phân loại ghế chuẩn -->
    <div class="standard-rules-info">
      <div class="info-card">
        <h4>🎯 Quy tắc phân loại ghế chuẩn</h4>
        <div class="classification-rules">
          <div class="rule-item">
            <span class="rule-range">Hàng A - D:</span>
            <span class="rule-type">Ghế thường</span>
          </div>
          <div class="rule-item">
            <span class="rule-range">Hàng E - L:</span>
            <span class="rule-type">Ghế VIP</span>
          </div>
          <div class="rule-item">
            <span class="rule-range">Hàng M - Z:</span>
            <span class="rule-type">Ghế đôi (tự động ghép cặp)</span>
          </div>
        </div>
        <p class="rule-note">
          💡 Hệ thống sẽ tạo toàn bộ ghế đơn trước, sau đó tự động phân loại và ghép ghế đôi
          <br>
          <small>⚠️ Backend yêu cầu: Luôn có ít nhất 1 hàng ghế đôi</small>
        </p>
      </div>
    </div>

    <!-- Thông tin ghế đôi -->
    <div class="couple-seat-info">
      <div class="info-card">
        <h4>💑 Cách hoạt động ghế đôi</h4>
        <div class="couple-explanation">
          <div class="explanation-step">
            <span class="step-number">1️⃣</span>
            <span class="step-text">Hệ thống tạo toàn bộ ghế đơn theo sức chứa phòng</span>
          </div>
          <div class="explanation-step">
            <span class="step-number">2️⃣</span>
            <span class="step-text">Tự động phân loại theo quy tắc hàng (A-D: thường, E-L: VIP, M-Z: đôi)</span>
          </div>
          <div class="explanation-step">
            <span class="step-number">3️⃣</span>
            <span class="step-text">Ghép 2 ghế đơn liền kề thành 1 ghế đôi (VD: M1-M2, M3-M4)</span>
          </div>
          <div class="explanation-step">
            <span class="step-number">4️⃣</span>
            <span class="step-text">Admin có thể chỉnh sửa thủ công nếu cần</span>
          </div>
        </div>
        <div class="couple-example">
          <strong>Ví dụ:</strong> Phòng 125m² → 83 ghế → Hàng A-M (13 hàng) → M1-M2, M3-M4, M5-M6... là ghế đôi
        </div>
      </div>
    </div>

    <!-- Hành Động -->
    <div class="form-actions">
      <button type="button" class="btn btn-secondary" @click="$emit('cancel')">Hủy</button>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted } from 'vue'
import { fetchRooms } from '../services/roomService.js'
import { fetchSeats } from '../services/seatService.js'

export default {
  name: 'SeatForm',
  props: {
    seat: {
      type: Object,
      default: null
    },
    isEdit: {
      type: Boolean,
      default: false
    }
  },
  emits: ['submit', 'cancel', 'auto-generate'],
  setup(props, { emit }) {
    const rooms = ref([])
    const seats = ref([])
    const selectedRoom = ref(null)

    const form = ref({
      idPhongChieu: null,
      tenPhongChieu: '',
      viTriGhe: '',
      trangThai: 'CON_TRONG'
    })

    // Tính số ghế tối đa dựa trên diện tích (1 ghế = 1.5m²)
    const maxSeats = computed(() => {
      if (!selectedRoom.value?.dienTichPhong) return 0
      return Math.floor(selectedRoom.value.dienTichPhong / 1.5)
    })

    // Đếm số ghế đã có trong phòng
    const existingSeats = computed(() => {
      if (!form.value.idPhongChieu) return 0
      return seats.value.filter(seat => seat.idPhongChieu === form.value.idPhongChieu).length
    })

    // Số ghế còn lại có thể thêm
    const remainingSeats = computed(() => {
      return Math.max(0, maxSeats.value - existingSeats.value)
    })

    // Load danh sách phòng và ghế
    const loadData = async () => {
      try {
        const roomsResponse = await fetchRooms()
        rooms.value = roomsResponse.data || []

        const seatsResponse = await fetchSeats()
        seats.value = seatsResponse.data?.content || []
      } catch (error) {
        console.error('Lỗi khi tải dữ liệu:', error)
      }
    }

    // Xử lý khi chọn phòng
    const onRoomChange = () => {
      const room = rooms.value.find(r => r.idPhongChieu === form.value.idPhongChieu)
      if (room) {
        selectedRoom.value = room
        form.value.tenPhongChieu = room.tenPhongChieu
      } else {
        selectedRoom.value = null
        form.value.tenPhongChieu = ''
      }
    }

    // Tính toán phân bố ghế theo quy tắc chuẩn
    const calculateSeatDistribution = computed(() => {
      if (!selectedRoom.value || remainingSeats.value <= 0) {
        console.log('⚠️ Không thể tính toán phân bố ghế:', {
          selectedRoom: selectedRoom.value,
          remainingSeats: remainingSeats.value
        })
        return null
      }

      const totalSeats = remainingSeats.value
      const soHangGhe = Math.min(26, Math.ceil(Math.sqrt(totalSeats)))
      const soGheMoiHang = Math.ceil(totalSeats / soHangGhe)

      // Phân bố theo quy tắc: A-D (thường), E-L (VIP), M-Z (đôi)
      // Backend bắt buộc phải có ít nhất 1 hàng ghế đôi
      let normalRows, vipRows, coupleRows

      if (soHangGhe <= 2) {
        // Phòng rất nhỏ: 1 thường, 0 VIP, 1 đôi (bắt buộc)
        normalRows = 1
        vipRows = 0
        coupleRows = 1
      } else if (soHangGhe <= 5) {
        // Phòng nhỏ: 2-3 thường, 1-2 VIP, 1 đôi (bắt buộc)
        normalRows = soHangGhe - 2
        vipRows = 1
        coupleRows = 1
      } else if (soHangGhe <= 8) {
        // Phòng trung bình: 3-4 thường, 2-3 VIP, 1 đôi (bắt buộc)
        normalRows = Math.min(4, soHangGhe - 2)
        vipRows = soHangGhe - normalRows - 1
        coupleRows = 1
      } else {
        // Phòng lớn: 4 thường, 8 VIP, còn lại đôi (ít nhất 1)
        normalRows = 4
        vipRows = 8
        coupleRows = Math.max(1, soHangGhe - 12)
      }

      const distribution = {
        totalRows: soHangGhe,
        seatsPerRow: soGheMoiHang,
        normalRows,
        vipRows,
        coupleRows,
        normalSeats: normalRows * soGheMoiHang,
        vipSeats: vipRows * soGheMoiHang,
        coupleSeats: coupleRows * soGheMoiHang,
        couplePairs: Math.floor((coupleRows * soGheMoiHang) / 2) // Số cặp ghế đôi
      }

      console.log('📊 Phân bố ghế được tính toán:', distribution)
      return distribution
    })

    // Tự động tạo ghế theo quy tắc chuẩn
    const autoGenerateSeats = () => {
      if (!selectedRoom.value || remainingSeats.value <= 0) {
        console.log('❌ Không thể tạo ghế: thiếu thông tin phòng hoặc số ghế còn lại <= 0')
        return
      }

      const distribution = calculateSeatDistribution.value
      if (!distribution) {
        console.log('❌ Không thể tạo ghế: không tính được phân bố ghế')
        return
      }

      console.log('🔄 Bắt đầu tạo ghế theo quy tắc chuẩn...')
      console.log('📊 Thông tin phòng:', selectedRoom.value)
      console.log('📊 Phân bố ghế:', distribution)

      // Validation dữ liệu trước khi gửi
      if (!selectedRoom.value.idPhongChieu ||
        !distribution.totalRows ||
        !distribution.seatsPerRow ||
        distribution.normalRows === undefined ||
        distribution.vipRows === undefined ||
        distribution.coupleRows === undefined) {
        console.error('❌ Dữ liệu không hợp lệ:', {
          idPhongChieu: selectedRoom.value.idPhongChieu,
          totalRows: distribution.totalRows,
          seatsPerRow: distribution.seatsPerRow,
          normalRows: distribution.normalRows,
          vipRows: distribution.vipRows,
          coupleRows: distribution.coupleRows
        })
        alert('❌ Dữ liệu không hợp lệ! Vui lòng kiểm tra lại thông tin phòng.')
        return
      }

      // Kiểm tra nếu phòng quá nhỏ và không có ghế đôi
      if (distribution.coupleRows === 0) {
        console.log('❌ Lỗi: Backend yêu cầu phải có ít nhất 1 hàng ghế đôi!')
        alert('❌ Lỗi hệ thống: Phòng này quá nhỏ để tạo ghế đôi. Vui lòng chọn phòng khác.')
        return
      }

      if (distribution.vipRows === 0) {
        console.log('❌ Lỗi: Backend yêu cầu phải có ít nhất 1 hàng ghế VIP!')
        alert('❌ Lỗi hệ thống: Phòng này quá nhỏ để tạo ghế VIP. Vui lòng chọn phòng khác.')
        return
      }

      console.log('✅ Validation passed:', {
        normalRows: distribution.normalRows,
        vipRows: distribution.vipRows,
        coupleRows: distribution.coupleRows
      })

      // Tạo payload cho endpoint auto-generate với quy tắc chuẩn
      const autoGenerateData = {
        idPhongChieu: Number(selectedRoom.value.idPhongChieu), // Đảm bảo là number
        soHangGhe: Number(distribution.totalRows),
        soGheMoiHang: Number(distribution.seatsPerRow),
        standardRules: true, // Flag sử dụng quy tắc chuẩn
        normalRows: Number(distribution.normalRows), // Hàng A-D
        vipRows: Number(distribution.vipRows), // Hàng E-L
        coupleRows: Number(distribution.coupleRows), // Hàng M-Z
        autoCouplePairing: distribution.coupleRows > 0, // Chỉ ghép cặp nếu có ghế đôi
        // Thêm các trường có thể backend cần
        loaiGheMacDinh: 'Thuong',
        giaGheCoBan: 50000.00
      }

      // Nếu không có ghế đôi, có thể cần gửi request khác
      if (distribution.coupleRows === 0) {
        console.log('📝 Phòng nhỏ - sẽ tạo chỉ ghế thường và VIP')
        // Có thể cần endpoint khác hoặc payload khác cho phòng nhỏ
      }

      console.log('📋 Dữ liệu gửi lên auto-generate:', autoGenerateData)
      console.log('🔍 Kiểm tra từng trường:')
      console.log('- idPhongChieu:', autoGenerateData.idPhongChieu, typeof autoGenerateData.idPhongChieu)
      console.log('- soHangGhe:', autoGenerateData.soHangGhe, typeof autoGenerateData.soHangGhe)
      console.log('- soGheMoiHang:', autoGenerateData.soGheMoiHang, typeof autoGenerateData.soGheMoiHang)
      console.log('- standardRules:', autoGenerateData.standardRules, typeof autoGenerateData.standardRules)
      console.log('- normalRows:', autoGenerateData.normalRows, typeof autoGenerateData.normalRows)
      console.log('- vipRows:', autoGenerateData.vipRows, typeof autoGenerateData.vipRows)
      console.log('- coupleRows:', autoGenerateData.coupleRows, typeof autoGenerateData.coupleRows)
      console.log('- autoCouplePairing:', autoGenerateData.autoCouplePairing, typeof autoGenerateData.autoCouplePairing)

      // Emit event để parent component xử lý
      emit('auto-generate', autoGenerateData)
    }

    onMounted(() => {
      loadData()
    })

    return {
      rooms,
      seats,
      selectedRoom,
      form,
      maxSeats,
      existingSeats,
      remainingSeats,
      calculateSeatDistribution,
      onRoomChange,
      autoGenerateSeats
    }
  },
  watch: {
    seat: {
      handler(newSeat) {
        if (newSeat) {
          // Chỉ lấy các trường cần thiết
          this.form = {
            idPhongChieu: newSeat.idPhongChieu,
            tenPhongChieu: newSeat.tenPhongChieu || '',
            viTriGhe: newSeat.viTriGhe || '',
            trangThai: newSeat.trangThai || 'CON_TRONG'
          }
          // Tìm phòng tương ứng
          const room = this.rooms.find(r => r.idPhongChieu === newSeat.idPhongChieu)
          if (room) {
            this.selectedRoom = room
          }
        }
      },
      immediate: true
    }
  },
  methods: {
  }
}
</script>

<style scoped>
.seat-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  max-width: 400px;
  margin: 0 auto;
}

.form-group label {
  font-weight: bold;
  margin-bottom: 0.5rem;
  display: block;
}

.form-group label span {
  color: #ef4444;
}

input,
select {
  width: 100%;
  padding: 0.5rem;
  font-size: 1rem;
  border: 1px solid #ccc;
  border-radius: 4px;
}

input[readonly] {
  background-color: #f9fafb;
  color: #6b7280;
}

/* Room Info Styles */
.room-info {
  margin: 1rem 0;
}

.info-card {
  background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 100%);
  border: 2px solid #0ea5e9;
  border-radius: 12px;
  padding: 1.5rem;
  box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
}

.info-card h4 {
  margin: 0 0 1rem 0;
  color: #0c4a6e;
  font-size: 1.1rem;
  font-weight: 700;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1rem;
}

.info-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0.75rem;
  background: white;
  border-radius: 8px;
  border: 1px solid #bae6fd;
}

.info-label {
  font-weight: 600;
  color: #0c4a6e;
}

.info-value {
  font-weight: 700;
  color: #0369a1;
  font-size: 1.1rem;
}

/* Auto Generate Styles */
.auto-generate-section {
  margin-top: 1.5rem;
  padding-top: 1.5rem;
  border-top: 2px solid #bae6fd;
  text-align: center;
}

.btn-auto-generate {
  background: linear-gradient(135deg, #10b981 0%, #059669 100%);
  color: white;
  border: none;
  padding: 1rem 2rem;
  border-radius: 12px;
  font-weight: 700;
  font-size: 1rem;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(16, 185, 129, 0.3);
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin: 0 auto 1rem auto;
}

.btn-auto-generate:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(16, 185, 129, 0.4);
}

.btn-icon {
  font-size: 1.2rem;
}

.auto-generate-info {
  color: #0c4a6e;
  font-size: 0.9rem;
  margin: 0;
  font-style: italic;
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
}

.btn {
  padding: 0.5rem 1rem;
  font-size: 1rem;
  border: none;
  border-radius: 4px;
  cursor: pointer;
}

.btn-primary {
  background-color: #007bff;
  color: white;
}

.btn-secondary {
  background-color: #6c757d;
  color: white;
}

/* Standard Rules Styles */
.standard-rules-info {
  margin: 1rem 0;
}

.classification-rules {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  margin: 1rem 0;
}

.rule-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0.75rem;
  background: white;
  border-radius: 8px;
  border: 1px solid #bae6fd;
}

.rule-range {
  font-weight: 600;
  color: #0c4a6e;
}

.rule-type {
  font-weight: 700;
  color: #0369a1;
  padding: 0.25rem 0.75rem;
  background: #e0f2fe;
  border-radius: 20px;
  font-size: 0.9rem;
}

.rule-note {
  color: #0c4a6e;
  font-size: 0.9rem;
  margin: 1rem 0 0 0;
  font-style: italic;
  text-align: center;
}

/* Couple Seat Styles */
.couple-seat-info {
  margin: 1rem 0;
}

.couple-note {
  color: #0c4a6e;
  font-size: 0.9rem;
  margin: 0 0 1rem 0;
  line-height: 1.5;
}

.couple-example {
  background: #f0f9ff;
  border: 1px solid #bae6fd;
  border-radius: 8px;
  padding: 0.75rem;
  color: #0c4a6e;
  font-size: 0.9rem;
}

/* Couple Explanation Styles */
.couple-explanation {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  margin: 1rem 0;
}

.explanation-step {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem;
  background: white;
  border-radius: 8px;
  border: 1px solid #bae6fd;
}

.step-number {
  font-size: 1.2rem;
  min-width: 2rem;
  text-align: center;
}

.step-text {
  color: #0c4a6e;
  font-size: 0.9rem;
  line-height: 1.4;
}

/* Distribution Preview Styles */
.distribution-preview {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 1rem;
  margin: 1rem 0;
}

.preview-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0.5rem 0;
  border-bottom: 1px solid #e2e8f0;
}

.preview-item:last-child {
  border-bottom: none;
}

.preview-label {
  font-weight: 600;
  color: #0c4a6e;
  font-size: 0.9rem;
}

.preview-value {
  font-weight: 700;
  color: #0369a1;
  font-size: 0.9rem;
}
</style>
