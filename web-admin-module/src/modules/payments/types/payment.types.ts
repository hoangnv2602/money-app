export interface BankAccountDto {
  bankName: string
  /** Null thì khách không thấy mã QR. */
  bankBin?: string | null
  accountNumber: string
  accountName: string
  isEnabled: boolean
  updatedAt?: string | null
}

/** Trùng số với `TransferOrderStatus` bên api/. */
export const TransferOrderStatus = { Pending: 1, Reported: 2, Paid: 3, Rejected: 4, Cancelled: 5 } as const

export interface TransferOrderDto {
  id: string
  planName: string
  code: string
  amount: number
  status: number
  createdAt: string
  reportedAt?: string | null
  processedAt?: string | null
  customerName?: string | null
  customerEmail?: string | null
}

export interface TransferOrderQuery {
  page: number
  pageSize: number
  status?: string
  search?: string
}
