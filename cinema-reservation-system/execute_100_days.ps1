# Script thực thi tạo suất chiếu cho 100 ngày
Write-Host "TAO SUAT CHIEU CHO 100 NGAY" -ForegroundColor Green
Write-Host "============================" -ForegroundColor Green

Write-Host "`nThong tin:" -ForegroundColor Cyan
Write-Host "- Bat dau: 25/09/2025" -ForegroundColor White
Write-Host "- Ket thuc: 03/01/2026" -ForegroundColor White
Write-Host "- So ngay: 100 ngay" -ForegroundColor White
Write-Host "- So suat/ngay: 4 suat (09:00, 13:00, 17:00, 21:00)" -ForegroundColor White
Write-Host "- Uoc tinh: ~1200 suat chieu" -ForegroundColor Green

Write-Host "`nCac phuong phap thuc hien:" -ForegroundColor Yellow
Write-Host "1. Su dung pgAdmin (KHUYEN NGHI)" -ForegroundColor Green
Write-Host "2. Su dung psql command line" -ForegroundColor Green
Write-Host "3. Su dung script PowerShell" -ForegroundColor Green

$choice = Read-Host "`nChon phuong phap (1-3)"

if ($choice -eq "1") {
    Write-Host "`nHUONG DAN SU DUNG PGADMIN:" -ForegroundColor Green
    Write-Host "1. Mo pgAdmin" -ForegroundColor White
    Write-Host "2. Ket noi den database cinema_reservation_system" -ForegroundColor White
    Write-Host "3. Mo file simple_100_days_showtimes.sql" -ForegroundColor White
    Write-Host "4. Copy toan bo noi dung va paste vao Query Tool" -ForegroundColor White
    Write-Host "5. Nhan F5 de thuc thi" -ForegroundColor White
    Write-Host "6. Cho doi ket qua (co the mat 1-2 phut)" -ForegroundColor Yellow
    
    Write-Host "`nNoi dung file SQL:" -ForegroundColor Cyan
    if (Test-Path "simple_100_days_showtimes.sql") {
        Get-Content "simple_100_days_showtimes.sql" | Write-Host -ForegroundColor White
    } else {
        Write-Host "Khong tim thay file!" -ForegroundColor Red
    }
}
elseif ($choice -eq "2") {
    Write-Host "`nSU DUNG PSQL COMMAND LINE:" -ForegroundColor Green
    
    # Kiểm tra psql
    $psqlPath = Get-Command psql -ErrorAction SilentlyContinue
    if (-not $psqlPath) {
        Write-Host "Khong tim thay psql. Tim PostgreSQL..." -ForegroundColor Yellow
        
        $possiblePaths = @(
            "C:\Program Files\PostgreSQL\16\bin\psql.exe",
            "C:\Program Files\PostgreSQL\15\bin\psql.exe",
            "C:\Program Files\PostgreSQL\14\bin\psql.exe"
        )
        
        foreach ($path in $possiblePaths) {
            if (Test-Path $path) {
                $psqlPath = $path
                break
            }
        }
    }
    
    if ($psqlPath) {
        Write-Host "Tim thay psql tai: $psqlPath" -ForegroundColor Green
        
        $confirm = Read-Host "Ban co muon thuc thi ngay? (y/n)"
        if ($confirm -eq "y" -or $confirm -eq "Y") {
            try {
                $env:PGPASSWORD = "123456"
                $result = & $psqlPath -h localhost -U postgres -d cinema_reservation_system -f "simple_100_days_showtimes.sql"
                Write-Host "Thuc thi thanh cong!" -ForegroundColor Green
                Write-Host $result -ForegroundColor White
            } catch {
                Write-Host "Loi: $($_.Exception.Message)" -ForegroundColor Red
            } finally {
                Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
            }
        }
    } else {
        Write-Host "Khong tim thay PostgreSQL. Vui long su dung pgAdmin." -ForegroundColor Red
    }
}
elseif ($choice -eq "3") {
    Write-Host "`nSU DUNG SCRIPT POWERSHELL:" -ForegroundColor Green
    Write-Host "Chay script auto_execute_showtimes.ps1" -ForegroundColor White
    
    if (Test-Path "auto_execute_showtimes.ps1") {
        $confirm = Read-Host "Ban co muon chay script nay? (y/n)"
        if ($confirm -eq "y" -or $confirm -eq "Y") {
            & .\auto_execute_showtimes.ps1
        }
    } else {
        Write-Host "Khong tim thay file auto_execute_showtimes.ps1" -ForegroundColor Red
    }
}
else {
    Write-Host "Lua chon khong hop le!" -ForegroundColor Red
}

Write-Host "`nKIEM TRA KET QUA:" -ForegroundColor Yellow
Write-Host "Sau khi thuc thi, chay lenh sau de kiem tra:" -ForegroundColor White
Write-Host "Invoke-WebRequest -Uri 'http://localhost:8081/api/suat-chieu/stats' -Method GET" -ForegroundColor Cyan

Write-Host "`nHoan thanh!" -ForegroundColor Green


