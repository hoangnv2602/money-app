"use client"

import { ChevronRight, Download, FileUp, UserRound } from "lucide-react"
import { useTheme } from "next-themes"
import Link from "next/link"
import type { ReactNode } from "react"
import { ConsentSetting } from "@/modules/assistant"
import { PushSetting } from "@/modules/notifications"
import { LegalLinks } from "@/shared/components/LegalLinks"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Section } from "@/shared/components/states"
import { en, language, LANGUAGES, setLanguage, t } from "@/shared/lib/i18n"
import { setMonthStart, useMonthStart } from "@/shared/lib/monthStart"
import { Field, Select } from "@/shared/ui/field"
import { currentMonth, MAX_START_DAY, monthSpan } from "@/shared/utils/month"

const THEMES = [
  { value: "system", label: t("Theo máy", "System") },
  { value: "light", label: t("Sáng", "Light") },
  { value: "dark", label: t("Tối", "Dark") },
]

const LinkRow = ({ href, icon, label, hint }: { href: string; icon: ReactNode; label: string; hint: string }) => (
  <Link href={href} className="flex items-center gap-3 rounded-xl p-3 hover:bg-subtle">
    <span aria-hidden className="grid size-10 shrink-0 place-items-center rounded-xl bg-primary/10 text-primary [&_svg]:size-5">
      {icon}
    </span>
    <span className="min-w-0 flex-1">
      <span className="block text-sm font-medium">{label}</span>
      <span className="block text-xs text-muted">{hint}</span>
    </span>
    <ChevronRight aria-hidden className="size-4 text-muted" />
  </Link>
)

export function SettingsPage() {
  const startDay = useMonthStart()
  const { theme, setTheme } = useTheme()
  const span = monthSpan(currentMonth(startDay))

  return (
    <>
      <PageHeader title={t("Cài đặt", "Settings")} />
      <div className="flex max-w-2xl flex-col gap-6">
        <Card className="p-2">
          <LinkRow href="/settings/account" icon={<UserRound />} label={t("Tài khoản", "Account")} hint={t("Hồ sơ, mật khẩu, thiết bị đang đăng nhập", "Profile, password, logged-in devices")} />
        </Card>
        <Section title={t("Hiển thị", "Display")}>
          <Card className="flex flex-col gap-5">
            <div className="flex flex-col gap-2">
              <Field label={t("Ngày bắt đầu tháng", "First day of the month")}>
                {(props) => (
                  <Select {...props} value={startDay} onChange={(event) => setMonthStart(Number(event.target.value))}>
                    {Array.from({ length: MAX_START_DAY }, (_, index) => (
                      <option key={index} value={index + 1}>{t(`Ngày ${index + 1}`, en`Day ${index + 1}`)}</option>
                    ))}
                  </Select>
                )}
              </Field>
              <p className="text-xs text-muted">
                {span && `${t(`Tháng này tính ${span}.`, en`This month runs ${span}.`)} `}
                {t("Áp dụng cho Tổng quan, Sổ giao dịch và ngân sách tháng tạo mới. Ngân sách đã tạo giữ nguyên kỳ cũ.", "Applies to Overview, Transactions and new monthly budgets. Existing budgets keep their period.")}
              </p>
            </div>
            <Field label={t("Ngôn ngữ", "Language")}>
              {(props) => (
                <Select {...props} value={language} onChange={(event) => setLanguage(event.target.value)}>
                  {LANGUAGES.map(({ code, name }) => (
                    <option key={code} value={code} lang={code}>
                      {name}
                    </option>
                  ))}
                </Select>
              )}
            </Field>
            <Field label={t("Giao diện", "Theme")}>
              {(props) => (
                <Select {...props} value={theme} onChange={(event) => setTheme(event.target.value)}>
                  {THEMES.map((item) => (
                    <option key={item.value} value={item.value}>
                      {item.label}
                    </option>
                  ))}
                </Select>
              )}
            </Field>
            <p className="text-xs text-muted">{t("Những cài đặt này chỉ lưu trên trình duyệt đang dùng.", "These settings are only saved in this browser.")}</p>
          </Card>
        </Section>
        <PushSetting />
        <ConsentSetting />
        <Section title={t("Dữ liệu", "Data")}>
          <Card className="p-2">
            <LinkRow href="/settings/import" icon={<FileUp />} label={t("Nhập từ file", "Import from a file")} hint={t("Chuyển giao dịch từ app khác hoặc bảng tính vào đây", "Bring transactions in from another app or a spreadsheet")} />
            <LinkRow href="/settings/export" icon={<Download />} label={t("Xuất ra file", "Export to a file")} hint={t("Tải giao dịch về dạng Excel hoặc CSV", "Download transactions as Excel or CSV")} />
          </Card>
        </Section>
        <LegalLinks />
      </div>
    </>
  )
}
