import Link from "next/link"
import { APP_NAME } from "@/configs/constants"
import { Logo } from "@/core/layouts/Logo"
import { serverLanguage } from "@/shared/lib/serverLanguage"
import { COMPANY_ADDRESS, COMPANY_NAME, CONTACT_EMAIL, IS_DRAFT } from "./company"
import { UPDATED_AT, type LegalLanguage, type LegalText } from "./document"

const LABELS = {
  vi: { updated: "Cập nhật", contact: "Liên hệ", operator: "Đơn vị vận hành", other: "English", draft: "Bản nháp: chưa điền tên đơn vị vận hành hoặc email liên hệ.", privacy: "Chính sách bảo mật", terms: "Điều khoản sử dụng" },
  en: { updated: "Updated", contact: "Contact", operator: "Operated by", other: "Tiếng Việt", draft: "Draft: the operator's name or contact email is missing.", privacy: "Privacy policy", terms: "Terms of use" },
}

export interface LegalPageProps {
  searchParams: Promise<{ lang?: string | string[] }>
}

/** App mở trang này kèm `?lang=`, vì ngôn ngữ chọn trong app có thể khác ngôn ngữ của trình duyệt. */
export async function legalLanguage(searchParams: LegalPageProps["searchParams"]): Promise<LegalLanguage> {
  const { lang } = await searchParams
  if (lang === "vi" || lang === "en") return lang
  return (await serverLanguage()) === "vi" ? "vi" : "en"
}

export async function LegalPage({ text, path, searchParams }: LegalPageProps & { text: LegalText; path: "/privacy" | "/terms" }) {
  const language = await legalLanguage(searchParams)
  const label = LABELS[language]
  const { title, intro, sections } = text[language]
  const sibling = path === "/privacy" ? "/terms" : "/privacy"

  return (
    // Trang Ả Rập và Do Thái vẫn xem bản tiếng Anh, nên chiều chữ theo văn bản chứ không theo trang.
    <main lang={language} dir="ltr" className="mx-auto max-w-2xl px-4 py-10">
      <div className="flex items-center gap-2 font-bold">
        <Logo className="size-8 text-primary" />
        {APP_NAME}
      </div>
      <h1 className="mt-8 text-3xl font-bold">{title}</h1>
      <p className="mt-2 text-sm text-muted">
        {label.updated}: {new Intl.DateTimeFormat(language, { dateStyle: "long", timeZone: "UTC" }).format(UPDATED_AT)}
      </p>
      {IS_DRAFT && <p className="mt-4 rounded-xl border border-expense p-3 text-sm text-expense">{label.draft}</p>}
      <p className="mt-6 leading-relaxed">{intro}</p>
      {sections.map(({ heading, body, items }) => (
        <section key={heading} className="mt-8">
          <h2 className="text-lg font-bold">{heading}</h2>
          {body && <p className="mt-2 leading-relaxed">{body}</p>}
          {items && (
            <ul className="mt-2 flex list-disc flex-col gap-2 ps-5 leading-relaxed">
              {items.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          )}
        </section>
      ))}
      <section className="mt-8">
        <h2 className="text-lg font-bold">{label.contact}</h2>
        <p className="mt-2 leading-relaxed">
          {label.operator}: {COMPANY_NAME || "…"}
          {COMPANY_ADDRESS && `, ${COMPANY_ADDRESS}`}
          <br />
          Email: {CONTACT_EMAIL ? <a href={`mailto:${CONTACT_EMAIL}`} className="text-primary hover:underline">{CONTACT_EMAIL}</a> : "…"}
        </p>
      </section>
      <nav className="mt-10 flex flex-wrap gap-6 border-t pt-6 text-sm text-primary">
        <Link href={`${sibling}?lang=${language}`} className="hover:underline">
          {sibling === "/privacy" ? label.privacy : label.terms}
        </Link>
        <Link href={`${path}?lang=${language === "vi" ? "en" : "vi"}`} className="hover:underline">
          {label.other}
        </Link>
      </nav>
    </main>
  )
}
