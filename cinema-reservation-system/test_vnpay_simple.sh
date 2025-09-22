#!/bin/bash

# Script test VNPay Payment - Cinema Reservation System
# Chạy trên Windows với Git Bash hoặc WSL

BASE_URL="http://localhost:8081"

echo "🎬 Testing VNPay Payment System"
echo "================================"

# 1. Test đăng nhập
echo "1. Testing login..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "tenDangNhap": "customer1",
    "matKhau": "123456"
  }')

echo "Login response: $LOGIN_RESPONSE"

# Extract token (cần cài jq để parse JSON)
# TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.token')
# echo "Token: $TOKEN"

echo ""
echo "2. Testing VNPay create URL..."
echo "GET $BASE_URL/api/vnpay/create?idHoaDon=1"
echo "Note: Cần token từ bước 1"

echo ""
echo "3. Testing VNPay callback..."
echo "GET $BASE_URL/api/vnpay/return?vnp_ResponseCode=00&vnp_TxnRef=123&vnp_Amount=25000000"

echo ""
echo "✅ Test script completed!"
echo "📝 Import VNPay_Payment_Test.postman_collection.json vào Postman để test đầy đủ"


















































