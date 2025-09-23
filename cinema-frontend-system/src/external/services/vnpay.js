// src/services/vnpay.js
import api from "../api";

export function createVNPayPayment(payload) {
  return api.post("/api/payment/vnpay/create", payload);
}

export function verifyVNPayReturn(query) {
  return api.get("/api/payment/vnpay/verify", { params: query });
}
