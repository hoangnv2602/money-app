/** Lỗi trong lớp vỏ response. `devices` chỉ có khi đăng nhập bị chặn vì đủ thiết bị. */
export interface ApiErrorBody {
  code: string
  message: string
  devices?: LoginDevice[] | null
  maxDevices?: number | null
}

export interface LoginDevice {
  id: string
  deviceName?: string | null
  platform?: string | null
  daysSinceLastSeen: number
}

export interface Paged<T> {
  items: T[]
  total: number
  page: number
  pageSize: number
}
