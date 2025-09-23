<template>
  <form @submit.prevent="handleSubmit" class="room-form">
    <div class="form-grid">
      <!-- Tên phòng -->
      <div class="form-group">
        <label for="tenPhongChieu">Tên phòng chiếu <span>*</span></label>
        <input id="tenPhongChieu" v-model="form.tenPhongChieu" type="text" required placeholder="Nhập tên phòng" />
      </div>
      <!-- Diện tích -->
      <div class="form-group">
        <label for="dienTichPhong">Diện tích (m²) <span>*</span></label>
        <input id="dienTichPhong" v-model.number="form.dienTichPhong" type="number" min="100" step="0.01" required
          placeholder="Nhập diện tích" />
        <div v-if="form.dienTichPhong !== null && form.dienTichPhong < 100" class="error-msg">Diện tích phải lớn hơn
          hoặc bằng 100 m²</div>
      </div>
      <!-- Trạng thái phòng -->
      <div class="form-group">
        <label>Trạng thái phòng</label>
        <span v-if="!isEdit" class="static-value">Hoạt động</span>
        <select v-else id="trangThaiPhongChieu" v-model="form.trangThaiPhongChieu" required>
          <option value="HOAT_DONG">Hoạt động</option>
          <option value="TAM_DUNG">Tạm dừng</option>
          <option value="DONG_CUA">Đóng cửa</option>
        </select>
      </div>
      <!-- ID Rạp Chiếu -->
      <div class="form-group">
        <label for="idRapChieu">Chọn Rạp Chiếu <span>*</span></label>
        <select id="idRapChieu" v-model.number="form.idRapChieu" required @change="fetchRapInfo">
          <option value="">-- Chọn rạp chiếu --</option>
          <option v-for="rap in rapChieuList" :key="rap.idRapChieu" :value="rap.idRapChieu">
            {{ rap.tenRapChieu }}
          </option>
        </select>
        <div v-if="rapError" class="error-msg">{{ rapError }}</div>
      </div>
      <!-- Tên Rạp Chiếu -->
      <div class="form-group">
        <label for="tenRapChieu">Tên rạp chiếu</label>
        <input id="tenRapChieu" v-model="form.tenRapChieu" type="text" readonly />
      </div>
      <!-- Địa chỉ -->
      <div class="form-group">
        <label for="diaChi">Địa chỉ rạp</label>
        <input id="diaChi" v-model="form.diaChi" type="text" readonly />
      </div>
      <!-- Số điện thoại -->
      <div class="form-group">
        <label for="soDienThoai">SĐT rạp</label>
        <input id="soDienThoai" v-model="form.soDienThoai" type="tel" readonly />
      </div>
      <!-- Trạng thái rạp -->
      <div class="form-group">
        <label for="trangThaiRapChieu">Trạng thái rạp</label>
        <span class="status-display" :class="getStatusClass(form.trangThaiRapChieu)">
          {{ getStatusLabel(form.trangThaiRapChieu) }}
        </span>
      </div>
    </div>
    <div class="form-actions">
      <button type="submit" class="btn btn-primary">{{ isEdit ? 'Cập nhật' : 'Thêm mới' }}</button>
      <button type="button" class="btn btn-secondary" @click="$emit('cancel')">Hủy</button>
    </div>
  </form>
</template>

<script setup>
import { reactive, ref, watch } from 'vue'
import axios from 'axios'

const props = defineProps({
  isEdit: Boolean,
  room: {
    type: Object,
    default: () => ({
      tenPhongChieu: '',
      dienTichPhong: null,
      trangThaiPhongChieu: 'HOAT_DONG',
      idRapChieu: '',
      tenRapChieu: '',
      diaChi: '',
      soDienThoai: '',
      trangThaiRapChieu: ''
    })
  }
})
const emit = defineEmits(['submit', 'cancel'])
const form = reactive({ ...props.room })
const rapError = ref('')
const rapChieuList = ref([])

// Fetch danh sách rạp chiếu khi component mount
async function fetchRapChieuList() {
  try {
    const res = await axios.get('http://localhost:8080/api/rap_chieu')
    rapChieuList.value = res.data || []
  } catch (error) {
    console.error('Lỗi khi lấy danh sách rạp chiếu:', error)
    rapChieuList.value = []
  }
}

// Gọi fetchRapChieuList khi component mount
fetchRapChieuList()

// Watch để tự động fetch thông tin rạp khi idRapChieu thay đổi
watch(() => form.idRapChieu, (newId, oldId) => {
  console.log('🔄 Watch: idRapChieu thay đổi từ', oldId, 'thành', newId)
  if (newId && newId !== oldId) {
    fetchRapInfo()
  }
}, { immediate: true })

// Force fetch thông tin rạp nếu form đã có idRapChieu (trường hợp edit)
if (form.idRapChieu) {
  console.log('🔄 Form đã có idRapChieu, force fetch thông tin rạp:', form.idRapChieu)
  fetchRapInfo()
}

// Function để hiển thị trạng thái rạp
function getStatusLabel(status) {
  switch (status) {
    case 'HOAT_DONG':
      return 'Hoạt động'
    case 'KHONG_HOAT_DONG':
      return 'Không hoạt động'
    case 'BAO_TRI':
      return 'Bảo trì'
    case 'TAM_DUNG':
      return 'Tạm dừng'
    case 'DONG_CUA':
      return 'Đóng cửa'
    default:
      return status || 'Chưa chọn rạp'
  }
}

function getStatusClass(status) {
  switch (status) {
    case 'HOAT_DONG':
      return 'status-active'
    case 'KHONG_HOAT_DONG':
      return 'status-inactive'
    case 'BAO_TRI':
      return 'status-maintenance'
    case 'TAM_DUNG':
      return 'status-paused'
    case 'DONG_CUA':
      return 'status-closed'
    default:
      return 'status-default'
  }
}

async function fetchRapInfo() {
  rapError.value = ''
  if (form.idRapChieu === '' || form.idRapChieu === null) {
    // Reset thông tin rạp khi không chọn
    console.log('🔄 Reset thông tin rạp vì không chọn rạp')
    form.tenRapChieu = ''
    form.diaChi = ''
    form.soDienThoai = ''
    form.trangThaiRapChieu = ''
    return
  }

  try {
    console.log('🔄 Fetching thông tin rạp chiếu cho ID:', form.idRapChieu)
    const res = await axios.get(`http://localhost:8080/api/rap_chieu/${form.idRapChieu}`)
    const data = res.data
    console.log('📥 API response data:', data)

    // Cập nhật thông tin rạp với fallback mạnh hơn
    form.tenRapChieu = data.tenRapChieu || data.ten_rap_chieu || ''
    form.diaChi = data.diaChi || data.dia_chi || ''
    form.soDienThoai = data.soDienThoai || data.so_dien_thoai || ''

    // Xử lý trạng thái rạp với fallback
    const trangThai = data.trangThaiRapChieu || data.trang_thai_rap_chieu || data.trangThai || data.trang_thai
    form.trangThaiRapChieu = trangThai || 'HOAT_DONG' // Mặc định là hoạt động nếu không có

    console.log('✅ Đã cập nhật thông tin rạp:', {
      tenRapChieu: form.tenRapChieu,
      diaChi: form.diaChi,
      soDienThoai: form.soDienThoai,
      trangThaiRapChieu: form.trangThaiRapChieu
    })

    // Kiểm tra trạng thái rạp chiếu
    if (form.trangThaiRapChieu === 'BAO_TRI' || form.trangThaiRapChieu === 'KHONG_HOAT_DONG') {
      rapError.value = 'Không thể thêm phòng vào rạp đang bảo trì hoặc không hoạt động!'
      form.tenRapChieu = ''
      form.diaChi = ''
      form.soDienThoai = ''
      form.trangThaiRapChieu = ''
      return
    }
  } catch (e) {
    console.error('❌ Lỗi khi fetch thông tin rạp chiếu:', e)
    console.error('❌ Error details:', e.response?.data)
    console.error('❌ Error status:', e.response?.status)

    form.tenRapChieu = ''
    form.diaChi = ''
    form.soDienThoai = ''
    form.trangThaiRapChieu = ''
    rapError.value = 'Không tìm thấy rạp với ID này!'
  }
}

function handleSubmit() {
  console.log('Vào handleSubmit, form:', { ...form });
  if (form.dienTichPhong === null || form.dienTichPhong < 100) {
    console.log('Lỗi diện tích');
    rapError.value = ''
    alert('Diện tích phòng phải lớn hơn hoặc bằng 100 m²!')
    return
  }
  if (form.idRapChieu === '' || form.idRapChieu === null || form.idRapChieu <= 0) {
    console.log('Lỗi idRapChieu');
    rapError.value = 'Vui lòng chọn rạp chiếu!'
    return
  }
  // Khi thêm mới, trạng thái phòng luôn là HOAT_DONG
  if (!props.isEdit) {
    form.trangThaiPhongChieu = 'HOAT_DONG'
  } else if (!form.trangThaiPhongChieu || form.trangThaiPhongChieu === '') {
    console.log('Lỗi trangThaiPhongChieu');
    alert('Trạng thái phòng không được để trống!')
    return
  }
  if (rapError.value) {
    console.log('Có rapError:', rapError.value);
    return
  }
  if (form.trangThaiRapChieu === 'BAO_TRI' || form.trangThaiRapChieu === 'KHONG_HOAT_DONG') {
    console.log('Rạp không hoạt động');
    rapError.value = 'Không thể thêm phòng vào rạp đang bảo trì hoặc không hoạt động!'
    return
  }

  // Chỉ gửi 4 trường cần thiết lên backend
  const dataToSubmit = {
    tenPhongChieu: form.tenPhongChieu,
    dienTichPhong: form.dienTichPhong,
    trangThaiPhongChieu: form.trangThaiPhongChieu,
    idRapChieu: form.idRapChieu
  }

  // Log dữ liệu gửi lên để debug
  console.log('Dữ liệu gửi lên:', dataToSubmit)
  console.log('trangThaiPhongChieu:', form.trangThaiPhongChieu)
  emit('submit', dataToSubmit)
}
</script>

<style scoped>
.room-form {
  max-width: 700px;
  padding: 24px;
  border: 1.5px solid #e0e7ef;
  border-radius: 14px;
  background: #fff;
  box-shadow: 0 4px 24px rgba(30, 136, 229, 0.08);
}

.form-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 18px 32px;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

label {
  font-weight: 600;
  color: #263238;
  margin-bottom: 2px;
  font-size: 1rem;
}

label span {
  color: #e53935;
  font-size: 1.1em;
}

input,
select,
textarea {
  width: 100%;
  padding: 10px 12px;
  border-radius: 8px;
  border: 1.5px solid #bdbdbd;
  font-size: 15px;
  box-sizing: border-box;
  background: #f8fafc;
  color: #222;
  transition: border 0.2s, box-shadow 0.2s;
}

input:focus,
select:focus,
textarea:focus {
  border: 1.5px solid #3949ab;
  outline: none;
  box-shadow: 0 0 0 2px #c5cae9;
  background: #fff;
  color: #222;
}

.error-msg {
  color: #e53935;
  font-size: 13px;
  margin-top: 2px;
}

/* Status Display Styles */
.status-display {
  display: inline-block;
  padding: 0.5rem 1rem;
  border-radius: 20px;
  font-weight: 600;
  font-size: 0.875rem;
  text-align: center;
  min-width: 100px;
}

.status-active {
  background: #d4edda;
  color: #155724;
  border: 1px solid #c3e6cb;
}

.status-inactive {
  background: #f8d7da;
  color: #721c24;
  border: 1px solid #f5c6cb;
}

.status-maintenance {
  background: #fff3cd;
  color: #856404;
  border: 1px solid #ffeaa7;
}

.status-paused {
  background: #d1ecf1;
  color: #0c5460;
  border: 1px solid #bee5eb;
}

.status-closed {
  background: #e2e3e5;
  color: #383d41;
  border: 1px solid #d6d8db;
}

.status-default {
  background: #f8f9fa;
  color: #6c757d;
  border: 1px solid #dee2e6;
}

.static-value {
  display: inline-block;
  background: #e3eafc;
  color: #3949ab;
  font-weight: 600;
  padding: 6px 14px;
  border-radius: 6px;
  font-size: 1rem;
  margin-top: 2px;
}

.form-actions {
  display: flex;
  gap: 12px;
  margin-top: 28px;
  justify-content: flex-end;
}

.btn-primary {
  background: linear-gradient(90deg, #10b981, #06b6d4);
  color: white;
  font-weight: 700;
  border: none;
  border-radius: 8px;
  padding: 10px 28px;
  font-size: 1.1rem;
  cursor: pointer;
  transition: background 0.2s;
}

.btn-primary:hover {
  background: linear-gradient(90deg, #06b6d4, #10b981);
}

.btn-secondary {
  background: #f3f4f6;
  color: #374151;
  border: 1.5px solid #bdbdbd;
  border-radius: 8px;
  padding: 10px 28px;
  font-size: 1.1rem;
  cursor: pointer;
  transition: background 0.2s;
}

.btn-secondary:hover {
  background: #e0e7ef;
}

@media (max-width: 900px) {
  .room-form {
    padding: 12px;
  }

  .form-grid {
    grid-template-columns: 1fr;
    gap: 14px 0;
  }

  .form-actions {
    flex-direction: column;
    gap: 10px;
  }
}
</style>
