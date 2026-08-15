// Global types
export interface BaseEntity {
  id: string
  createdAt: string
  updatedAt?: string
}

export interface PaginationParams {
  page?: number
  pageSize?: number
  search?: string
}

export interface PaginatedResponse<T> {
  items: T[]
  total: number
  page: number
  pageSize: number
  totalPages: number
}

export interface ApiResponse<T> {
  data: T
  message?: string
}

export interface ApiErrorResponse {
  message: string
  code?: string
}