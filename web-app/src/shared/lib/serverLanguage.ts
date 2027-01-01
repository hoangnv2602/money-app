import type { Metadata } from "next"
import { cookies, headers } from "next/headers"
import { LANGUAGE_COOKIE, LANGUAGES, pickLanguage, translate } from "@/shared/lib/i18n"

export async function serverLanguage(): Promise<string> {
  return pickLanguage((await cookies()).get(LANGUAGE_COOKIE)?.value, (await headers()).get("accept-language"))
}

/** Undefined với tiếng Việt và tiếng Anh: hai thứ tiếng đó viết ngay trong code. */
export async function messagesOf(code: string): Promise<Record<string, string> | undefined> {
  if (code === "vi" || code === "en" || !LANGUAGES.some((item) => item.code === code)) return undefined
  return (await import(`@/messages/${code}.json`)).default
}

export async function serverText(vietnamese: string, english: string) {
  const code = await serverLanguage()
  return translate(code, await messagesOf(code), vietnamese, english)
}

/** Dùng làm `generateMetadata` của trang. */
export const pageTitle =
  (vietnamese: string, english: string, rest?: Metadata) => async (): Promise<Metadata> => ({ ...rest, title: await serverText(vietnamese, english) })
