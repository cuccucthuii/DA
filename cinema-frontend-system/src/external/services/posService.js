import api from "../api";
import {
  SUAT_CHIEU_ENDPOINTS,
  GHE_NGOI_ENDPOINTS,
  INVOICE_ENDPOINTS,
} from "../constants/api";

export async function fetchScheduleById(scheduleId) {
  return api.get(`${SUAT_CHIEU_ENDPOINTS.GET_BY_ID}/${scheduleId}`);
}

export async function fetchSeatsByRoom(roomId) {
  return api.get(`${GHE_NGOI_ENDPOINTS.GET_BY_ROOM}/${roomId}`);
}

export async function createPOSInvoice(payload) {
  return api.post(INVOICE_ENDPOINTS.ADD, payload);
}
