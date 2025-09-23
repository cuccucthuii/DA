<template>
    <div class="pagination-section" v-if="totalPages > 1">
        <div class="pagination-info">
            Hiển thị {{ currentItemsCount }} {{ itemName }} trên tổng số {{ totalItems }} {{ itemName }}
        </div>
        <div class="pagination-controls">
            <!-- Nút Trang đầu -->
            <button class="pagination-btn" @click="goToFirstPage" :disabled="currentPage === 1" title="Trang đầu">
                ⏮️ Trang đầu
            </button>

            <!-- Nút Trang trước -->
            <button class="pagination-btn" @click="prevPage" :disabled="currentPage === 1" title="Trang trước">
                ⬅️ Trang trước
            </button>

            <!-- Số trang -->
            <span class="page-numbers">
                <button v-for="page in visiblePages" :key="page" class="page-btn"
                    :class="{ active: page === currentPage }" @click="goToPage(page)">
                    {{ page }}
                </button>
            </span>

            <!-- Nút Trang sau -->
            <button class="pagination-btn" @click="nextPage" :disabled="currentPage === totalPages" title="Trang sau">
                Trang sau ➡️
            </button>

            <!-- Nút Trang cuối -->
            <button class="pagination-btn" @click="goToLastPage" :disabled="currentPage === totalPages"
                title="Trang cuối">
                Trang cuối ⏭️
            </button>
        </div>
    </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
    currentPage: {
        type: Number,
        required: true
    },
    totalPages: {
        type: Number,
        required: true
    },
    currentItemsCount: {
        type: Number,
        required: true
    },
    totalItems: {
        type: Number,
        required: true
    },
    itemName: {
        type: String,
        default: 'mục'
    },
    maxVisiblePages: {
        type: Number,
        default: 5
    }
})

const emit = defineEmits(['page-change'])

const visiblePages = computed(() => {
    const pages = []
    const maxVisible = props.maxVisiblePages
    let start = Math.max(1, props.currentPage - Math.floor(maxVisible / 2))
    let end = Math.min(props.totalPages, start + maxVisible - 1)

    if (end - start < maxVisible - 1) {
        start = Math.max(1, end - maxVisible + 1)
    }

    for (let i = start; i <= end; i++) {
        pages.push(i)
    }

    return pages
})

function goToPage(page) {
    if (page >= 1 && page <= props.totalPages) {
        emit('page-change', page)
    }
}

function nextPage() {
    if (props.currentPage < props.totalPages) {
        emit('page-change', props.currentPage + 1)
    }
}

function prevPage() {
    if (props.currentPage > 1) {
        emit('page-change', props.currentPage - 1)
    }
}

function goToFirstPage() {
    if (props.currentPage > 1) {
        emit('page-change', 1)
    }
}

function goToLastPage() {
    if (props.currentPage < props.totalPages) {
        emit('page-change', props.totalPages)
    }
}
</script>

<style scoped>
.pagination-section {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-top: 24px;
    padding: 16px 24px;
    background: white;
    border-radius: 12px;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.pagination-info {
    font-size: 14px;
    color: #666;
    font-weight: 500;
}

.pagination-controls {
    display: flex;
    align-items: center;
    gap: 8px;
}

.pagination-btn {
    padding: 8px 12px;
    border: 1px solid #e1e5e9;
    background: white;
    color: #374151;
    border-radius: 6px;
    cursor: pointer;
    font-size: 13px;
    font-weight: 500;
    transition: all 0.2s ease;
    display: flex;
    align-items: center;
    gap: 4px;
}

.pagination-btn:hover:not(:disabled) {
    background: #f3f4f6;
    border-color: #d1d5db;
    transform: translateY(-1px);
}

.pagination-btn:disabled {
    opacity: 0.5;
    cursor: not-allowed;
    transform: none;
}

.page-numbers {
    display: flex;
    gap: 4px;
    margin: 0 8px;
}

.page-btn {
    width: 36px;
    height: 36px;
    border: 1px solid #e1e5e9;
    background: white;
    color: #374151;
    border-radius: 6px;
    cursor: pointer;
    font-size: 14px;
    font-weight: 500;
    transition: all 0.2s ease;
    display: flex;
    align-items: center;
    justify-content: center;
}

.page-btn:hover {
    background: #f3f4f6;
    border-color: #d1d5db;
    transform: translateY(-1px);
}

.page-btn.active {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
    border-color: #667eea;
    box-shadow: 0 2px 4px rgba(102, 126, 234, 0.3);
}

.page-btn.active:hover {
    transform: translateY(-1px);
    box-shadow: 0 4px 8px rgba(102, 126, 234, 0.4);
}

/* Responsive */
@media (max-width: 768px) {
    .pagination-section {
        flex-direction: column;
        gap: 16px;
        text-align: center;
    }

    .pagination-controls {
        flex-wrap: wrap;
        justify-content: center;
    }

    .pagination-btn {
        font-size: 12px;
        padding: 6px 10px;
    }

    .page-btn {
        width: 32px;
        height: 32px;
        font-size: 12px;
    }
}
</style>
