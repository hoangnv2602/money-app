import { API_BASE_URL } from "@/configs/constants"
import { en, language, t } from "@/shared/lib/i18n"
import { getDeviceId, getSession, setSession } from "./session"
import type { ApiErrorBody, Paged } from "./types"

interface Envelope {
  data: unknown
  error?: ApiErrorBody | null
  meta?: { page: number; pageSize: number; total: number } | null
}

export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
    public body?: ApiErrorBody | null,
  ) {
    super(message)
    this.name = "ApiError"
  }
}

interface Options {
  method?: "GET" | "POST" | "PUT" | "DELETE"
  body?: unknown
  /** Gửi thẳng nội dung này thay vì JSON, dùng cho ảnh. */
  blob?: Blob
  /** false cho đăng nhập: 401 ở đó là sai mật khẩu, không phải hết phiên. */
  auth?: boolean
}

async function send(path: string, { method = "GET", body, blob, auth = true }: Options): Promise<Response> {
  const token = auth ? getSession()?.accessToken : undefined
  try {
    return await fetch(`${API_BASE_URL}/api${path}`, {
      method,
      headers: {
        "Content-Type": blob?.type || "application/json",
        // Server dựa vào đây để báo cho các máy khác mà không báo lại chính máy vừa ghi.
        "X-Device-Id": getDeviceId(),
        // Server cắt ngày theo múi giờ này.
        "X-Time-Zone": Intl.DateTimeFormat().resolvedOptions().timeZone,
        // Trình duyệt tự gửi ngôn ngữ của nó, còn câu báo lỗi phải cùng thứ tiếng với trang.
        "Accept-Language": language,
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: blob ?? (body === undefined ? undefined : JSON.stringify(body)),
    })
  } catch {
    throw new ApiError(t("Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.", "Couldn't reach the server. Check your connection and try again."), 0)
  }
}

async function readEnvelope(response: Response): Promise<Envelope | null> {
  const text = await response.text()
  if (!text) return null
  try {
    return JSON.parse(text) as Envelope
  } catch {
    return null
  }
}

/**
 * Đổi token mới. API huỷ refresh token cũ ngay khi dùng, nên hai lời gọi cùng lúc (kể cả ở
 * hai tab) mà cùng gửi một token thì lời gọi sau bị đá ra khỏi phiên. Khoá theo trình duyệt,
 * và vào được khoá rồi thì xem tab khác đã đổi xong chưa.
 */
async function refresh(usedToken: string): Promise<boolean> {
  const run = async () => {
    const session = getSession()
    if (!session) return false
    if (session.accessToken !== usedToken) return true

    const response = await send("/auth/refresh", {
      method: "POST",
      body: { refreshToken: session.refreshToken },
      auth: false,
    })
    if (response.status === 401) {
      setSession(null)
      return false
    }
    // Máy chủ đang lỗi thì không phải hết phiên, đừng đăng xuất người dùng.
    if (!response.ok) throw new ApiError(t("Máy chủ đang bận, vui lòng thử lại.", "The server is busy. Please try again."), response.status)

    const data = (await readEnvelope(response))?.data as { accessToken: string; refreshToken: string }
    setSession({ ...session, accessToken: data.accessToken, refreshToken: data.refreshToken })
    return true
  }

  return navigator.locks ? navigator.locks.request("session-refresh", run) : run()
}

async function requestRaw(path: string, options: Options = {}): Promise<Response> {
  const usedToken = getSession()?.accessToken
  let response = await send(path, options)

  if (response.status === 401 && options.auth !== false && usedToken && (await refresh(usedToken))) {
    response = await send(path, options)
  }

  if (!response.ok) {
    const envelope = await readEnvelope(response)
    throw new ApiError(
      envelope?.error?.message ?? t(`Có lỗi xảy ra (mã ${response.status}). Vui lòng thử lại.`, en`Something went wrong (code ${response.status}). Please try again.`),
      response.status,
      envelope?.error,
    )
  }
  return response
}

const request = async (path: string, options?: Options) => readEnvelope(await requestRaw(path, options))

export const http = {
  get: async <T>(path: string) => (await request(path))?.data as T,
  /** Ảnh trả thẳng nội dung, không có lớp vỏ. */
  getBlob: async (path: string) => (await requestRaw(path)).blob(),
  getPaged: async <T>(path: string): Promise<Paged<T>> => {
    const envelope = await request(path)
    return {
      items: (envelope?.data ?? []) as T[],
      total: envelope?.meta?.total ?? 0,
      page: envelope?.meta?.page ?? 1,
      pageSize: envelope?.meta?.pageSize ?? 0,
    }
  },
  post: async <T>(path: string, body: unknown, options?: Pick<Options, "auth">) =>
    (await request(path, { method: "POST", body, ...options }))?.data as T,
  postBlob: async <T>(path: string, blob: Blob) => (await request(path, { method: "POST", blob }))?.data as T,
  put: async <T>(path: string, body: unknown) => (await request(path, { method: "PUT", body }))?.data as T,
  putBlob: async (path: string, blob: Blob) => {
    await requestRaw(path, { method: "PUT", blob })
  },
  delete: async (path: string) => {
    await request(path, { method: "DELETE" })
  },
}

export const errorMessage = (error: unknown) =>
  error instanceof ApiError ? error.message : t("Có lỗi xảy ra. Vui lòng thử lại.", "Something went wrong. Please try again.")
