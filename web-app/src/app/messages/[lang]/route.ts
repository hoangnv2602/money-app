import { messagesOf } from "@/shared/lib/serverLanguage"

/** Bản dịch dưới dạng script, để có sẵn trước khi code của trang chạy (chữ ở hằng số cấp module được tính ngay lúc đó). */
export async function GET(_: Request, { params }: { params: Promise<{ lang: string }> }) {
  const messages = await messagesOf((await params).lang)
  if (!messages) return new Response(null, { status: 404 })
  return new Response(`globalThis.__messages=${JSON.stringify(messages)}`, {
    headers: { "Content-Type": "text/javascript; charset=utf-8", "Cache-Control": "public, max-age=3600" },
  })
}
