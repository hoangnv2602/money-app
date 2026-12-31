import { http } from "@/shared/lib"
import { withQuery } from "@/shared/lib/query"
import type { BankAccountDto, TransferOrderDto, TransferOrderQuery } from "@/modules/payments/types"
import type { BankAccountFormData } from "@/modules/payments/schemas"

export const paymentsApi = {
  getBankAccount: () => http.get<BankAccountDto>("/api/payments/bank-account"),
  updateBankAccount: (data: BankAccountFormData) => http.put<BankAccountDto>("/api/payments/bank-account", data),
  getOrders: (query: TransferOrderQuery) => http.getPaged<TransferOrderDto>(withQuery("/api/payments/orders", query)),
  confirm: (id: string) => http.post<TransferOrderDto>(`/api/payments/orders/${id}/confirm`, {}),
  reject: (id: string) => http.post<TransferOrderDto>(`/api/payments/orders/${id}/reject`, {}),
}
