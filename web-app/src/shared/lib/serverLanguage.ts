import type { Metadata } from "next"
import { cookies, headers } from "next/headers"
import { LANGUAGE_COOKIE, pickLanguage, type Language } from "@/shared/lib/i18n"

export async function serverLanguage(): Promise<Language> {
  return pickLanguage((await cookies()).get(LANGUAGE_COOKIE)?.value, (await headers()).get("accept-language"))
}

export const serverText = async (vietnamese: string, english: string) =>
  (await serverLanguage()) === "vi" ? vietnamese : english

/** Dùng làm `generateMetadata` của trang. */
export const pageTitle =
  (vietnamese: string, english: string, rest?: Metadata) => async (): Promise<Metadata> => ({ ...rest, title: await serverText(vietnamese, english) })
