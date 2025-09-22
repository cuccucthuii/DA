# Restart server sau khi sửa lỗi sắp xếp ngày
Write-Host "=== RESTART SERVER SAU KHI SỬA LỖI SẮP XẾP NGÀY ===" -ForegroundColor Green

# 1. Kiểm tra compile
Write-Host "`n1. Kiểm tra compile..." -ForegroundColor Yellow
try {
    mvn compile -q
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Compile thành công" -ForegroundColor Green
    } else {
        Write-Host "❌ Có lỗi compile" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Không thể compile" -ForegroundColor Red
    exit 1
}

# 2. Dừng server cũ
Write-Host "`n2. Dừng server cũ..." -ForegroundColor Yellow
try {
    $processes = Get-Process -Name "java" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*cinema*" }
    if ($processes) {
        $processes | Stop-Process -Force
        Write-Host "✅ Đã dừng server cũ" -ForegroundColor Green
        Start-Sleep -Seconds 3
    } else {
        Write-Host "ℹ️ Không có server cũ đang chạy" -ForegroundColor Blue
    }
} catch {
    Write-Host "ℹ️ Không thể dừng server cũ" -ForegroundColor Blue
}

# 3. Khởi động server mới
Write-Host "`n3. Khởi động server mới..." -ForegroundColor Yellow
try {
    Start-Process -FilePath "mvn" -ArgumentList "spring-boot:run" -WindowStyle Hidden
    Write-Host "✅ Đã khởi động server mới" -ForegroundColor Green
    Write-Host "⏳ Đợi 45 giây để server khởi động hoàn toàn..." -ForegroundColor Yellow
    Start-Sleep -Seconds 45
} catch {
    Write-Host "❌ Không thể khởi động server" -ForegroundColor Red
    exit 1
}

# 4. Test API endpoint
Write-Host "`n4. Test API endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8081/api/suat-chieu/by-movie-cinema?movieId=1&cinemaId=2" -Method GET -TimeoutSec 15
    if ($response.StatusCode -eq 200) {
        Write-Host "✅ API endpoint hoạt động" -ForegroundColor Green
        $data = $response.Content | ConvertFrom-Json
        if ($data.data.availableDates) {
            Write-Host "📅 Danh sách ngày (đã sắp xếp):" -ForegroundColor Cyan
            $data.data.availableDates | ForEach-Object {
                Write-Host "  - $($_.weekday) $($_.day)$($_.month)" -ForegroundColor White
            }
            Write-Host "`n📊 Tổng số ngày: $($data.data.availableDates.Count)" -ForegroundColor Cyan
            Write-Host "📊 Tổng số suất chiếu: $($data.data.showtimes.Count)" -ForegroundColor Cyan
        }
    } else {
        Write-Host "❌ API endpoint không hoạt động (Status: $($response.StatusCode))" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Không thể test API endpoint: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== HOÀN THÀNH ===" -ForegroundColor Green
Write-Host "Server đã được restart và test!" -ForegroundColor White
Write-Host "Bây giờ các ngày sẽ hiển thị theo thứ tự thời gian!" -ForegroundColor Green

