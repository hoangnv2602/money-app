import { API_BASE_URL } from "@/configs/constants"
import { getAuthToken } from "@/modules/auth/store"

export interface ApiEnvelope<T = unknown> {
  success: boolean
  data: T | null
  error?: { code: string; message: string; traceId?: string; validationErrors?: Record<string, string[]> } | null
  meta?: { page: number; pageSize: number; total: number; totalPages: number } | null
}

export interface PagedResponse<T> {
  items: T[]
  total: number
  page: number
  pageSize: number
}

interface ApiOptions {
  method?: string
  body?: unknown
  headers?: Record<string, string>
}

export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
    public endpoint: string
  ) {
    super(message)
    this.name = "ApiError"
  }
}

class ApiClient {
  private getHeaders(): Record<string, string> {
    if (typeof window === "undefined") return {}
    const token = getAuthToken()
    return {
      "Content-Type": "application/json",
      // Server cắt ngày theo múi giờ này.
      "X-Time-Zone": Intl.DateTimeFormat().resolvedOptions().timeZone,
      // Trang quản trị chỉ có tiếng Việt, trong khi trình duyệt tự gửi ngôn ngữ của nó.
      "Accept-Language": "vi",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    }
  }

  private async handleResponse<T>(response: Response): Promise<T> {
    const envelope = await this.readEnvelope(response)

    if (!response.ok) {
      if (response.status === 401) {
        localStorage.removeItem("auth_token")
        localStorage.removeItem("auth_user")
        if (typeof window !== "undefined") {
          // Deliberate full reload rather than router.push: it drops the React Query
          // cache and every in-memory store that belonged to the expired session.
          // This runs outside React, so no router is available here anyway.
          // eslint-disable-next-line @next/next/no-location-assign-relative-destination
          window.location.href = "/login"
        }
      }
      const endpoint = response.url.replace(API_BASE_URL, "") || "unknown"
      const message =
        envelope?.error?.message ?? `Máy chủ báo lỗi (HTTP ${response.status})`
      throw new ApiError(message, response.status, endpoint)
    }

    return (envelope?.data ?? {}) as T
  }

  /**
   * The API answers with { success, data, error, meta } on every route.
   * Returns null for empty bodies (204) and for non-JSON payloads.
   */
  private async readEnvelope(response: Response): Promise<ApiEnvelope | null> {
    const text = await response.text().catch(() => "")
    if (!text) return null
    try {
      return JSON.parse(text) as ApiEnvelope
    } catch {
      return { success: false, data: null, error: { code: "INVALID_RESPONSE", message: text.slice(0, 200) } }
    }
  }

  async get<T>(endpoint: string): Promise<T> {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: "GET",
      headers: this.getHeaders(),
    })
    return this.handleResponse<T>(response)
  }

  /** GET for list endpoints: merges `data` (the rows) with `meta` (the paging numbers). */
  async getPaged<T>(endpoint: string): Promise<PagedResponse<T>> {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: "GET",
      headers: this.getHeaders(),
    })
    const envelope = await this.readEnvelope(response)

    if (!response.ok) {
      const message = envelope?.error?.message ?? `Máy chủ báo lỗi (HTTP ${response.status})`
      throw new ApiError(message, response.status, endpoint)
    }

    return {
      items: (envelope?.data ?? []) as T[],
      total: envelope?.meta?.total ?? 0,
      page: envelope?.meta?.page ?? 1,
      pageSize: envelope?.meta?.pageSize ?? 0,
    }
  }

  async post<T>(endpoint: string, body: unknown): Promise<T> {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: "POST",
      headers: this.getHeaders(),
      body: JSON.stringify(body),
    })
    return this.handleResponse<T>(response)
  }

  async put<T>(endpoint: string, body: unknown): Promise<T> {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: "PUT",
      headers: this.getHeaders(),
      body: JSON.stringify(body),
    })
    return this.handleResponse<T>(response)
  }

  async delete<T>(endpoint: string): Promise<T> {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: "DELETE",
      headers: this.getHeaders(),
    })
    return this.handleResponse<T>(response)
  }

  async request<T>(endpoint: string, options: ApiOptions = {}): Promise<T> {
    const { method = "GET", body, headers } = options
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method,
      headers: { ...this.getHeaders(), ...headers },
      body: body ? JSON.stringify(body) : undefined,
    })
    return this.handleResponse<T>(response)
  }
}

export const http = new ApiClient()