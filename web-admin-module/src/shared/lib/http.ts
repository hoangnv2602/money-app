import { API_BASE_URL } from "@/configs/constants"
import { getAuthToken } from "@/modules/auth/store/auth.store"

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
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    }
  }

  private async handleResponse<T>(response: Response): Promise<T> {
    if (!response.ok) {
      if (response.status === 401) {
        localStorage.removeItem("auth_token")
        localStorage.removeItem("auth_user")
        if (typeof window !== "undefined") {
          window.location.href = "/login"
        }
      }
      const text = await response.text().catch(() => "")
      const endpoint = response.url.replace(API_BASE_URL, "") || "unknown"
      let message = `Request failed (HTTP ${response.status})`
      if (text) {
        try {
          const json = JSON.parse(text)
          message = json.message || message
        } catch {
          message = text.slice(0, 200) || message
        }
      }
      throw new ApiError(message, response.status, endpoint)
    }

    // Prevent "Unexpected end of JSON input" on empty response bodies
    const text = await response.text()
    if (!text) return {} as T
    return JSON.parse(text) as T
  }

  async get<T>(endpoint: string): Promise<T> {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      method: "GET",
      headers: this.getHeaders(),
    })
    return this.handleResponse<T>(response)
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