import api from "./api";
import { INVOICE_ENDPOINTS } from "../constants/api";

export function createInvoice(data) {
  return api.post(INVOICE_ENDPOINTS.ADD, data);
}
