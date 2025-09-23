<template>
  <div class="movie-trash-page">
    <div class="page-header">
      <h1>🗑️ Thùng rác phim</h1>
      <router-link to="/admin/movies" class="btn btn-secondary">← Quay lại danh sách</router-link>
    </div>

    <div class="table-container">
      <table v-if="trashMovies.length" class="data-table">
        <thead>
          <tr>
            <th>STT</th>
            <th>Tên phim</th>
            <th>Trạng thái</th>
            <th>Ngày xóa</th>

          </tr>
        </thead>
        <tbody>
          <tr v-for="(m, idx) in trashMovies" :key="m.idPhim">
            <td>{{ idx + 1 }}</td>
            <td>{{ m.tenPhim }}</td>
            <td><span class="badge">Đã xóa mềm</span></td>
            <td>{{ formatDate(m.ngayXoa || m.ngayCapNhat || m.ngayTao) }}</td>
          </tr>
        </tbody>
      </table>

      <div v-else class="empty-state">Không có phim trong thùng rác.</div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { fetchMovies } from '@/services/movieService'

const trashMovies = ref([])
const loading = ref(false)

async function loadTrash() {
  const res = await fetchMovies()
  const all = res.data || []
  let list = all.filter(m => m.daXoa === true || m.deleted === true || m.trangThai === 'DA_XOA' || m.isDeleted)
  // Nhận snapshot nếu vừa xóa mềm và BE chưa trả kịp
  try {
    const snap = JSON.parse(localStorage.getItem('movieJustDeleted') || 'null')
    if (snap && (snap.daXoa === true)) {
      const exists = list.some(x => (x.idPhim || x.id) === (snap.idPhim || snap.id))
      if (!exists) list.unshift(snap)
    }
  } catch { }
  trashMovies.value = list
}

onMounted(loadTrash)
// Lắng nghe soft-delete để cập nhật ngay nếu đang ở trash
try { window.addEventListener('movieSoftDeleted', loadTrash) } catch { }

function formatDate(dateStr) {
  if (!dateStr) return ''
  try {
    const d = new Date(dateStr)
    if (isNaN(d.getTime())) return ''
    const dd = String(d.getDate()).padStart(2, '0')
    const mm = String(d.getMonth() + 1).padStart(2, '0')
    const yyyy = d.getFullYear()
    return `${dd}/${mm}/${yyyy}`
  } catch { return '' }
}

function getId(item) { return item.idPhim || item.id || item.id_phim }


</script>

<style scoped>
.movie-trash-page {
  padding: 32px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.btn {
  padding: 10px 14px;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 600;
}

.btn-primary {
  background: linear-gradient(135deg, #10b981 0%, #059669 100%);
  color: #fff;
}

.btn-secondary {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;
}

.data-table {
  width: 100%;
  border-collapse: collapse;
  background: #fff;
}

.data-table th,
.data-table td {
  padding: 12px;
  border-bottom: 1px solid #e5e7eb;
  text-align: left;
}

.badge {
  background: #f59e0b;
  color: #111827;
  padding: 4px 8px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 700;
}

.empty-state {
  padding: 24px;
  text-align: center;
  color: #6b7280;
}
</style>