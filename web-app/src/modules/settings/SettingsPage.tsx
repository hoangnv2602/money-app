"use client"

import { ChevronRight, Download, FileUp, UserRound } from "lucide-react"
import { useTheme } from "next-themes"
import Link from "next/link"
import type { ReactNode } from "react"
import { ConsentSetting } from "@/modules/assistant"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Section } from "@/shared/components/states"
import { setMonthStart, useMonthStart } from "@/shared/lib/monthStart"
import { Field, Select } from "@/shared/ui/field"
import { currentMonth, MAX_START_DAY, monthSpan } from "@/shared/utils/month"

const THEMES = [
  { value: "system", label: "Theo máy" },
  { value: "light", label: "Sáng" },
  { value: "dark", label: "Tối" },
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
      <PageHeader title="Cài đặt" />
      <div className="flex max-w-2xl flex-col gap-6">
        <Card className="p-2">
          <LinkRow href="/settings/account" icon={<UserRound />} label="Tài khoản" hint="Hồ sơ, mật khẩu, thiết bị đang đăng nhập" />
        </Card>
        <Section title="Hiển thị">
          <Card className="flex flex-col gap-5">
            <div className="flex flex-col gap-2">
              <Field label="Ngày bắt đầu tháng">
                {(props) => (
                  <Select {...props} value={startDay} onChange={(event) => setMonthStart(Number(event.target.value))}>
                    {Array.from({ length: MAX_START_DAY }, (_, index) => (
                      <option key={index} value={index + 1}>
                        Ngày {index + 1}
                      </option>
                    ))}
                  </Select>
                )}
              </Field>
              <p className="text-xs text-muted">
                {span ? `Tháng này tính ${span}. ` : ""}Áp dụng cho Tổng quan, Sổ giao dịch và ngân sách tháng tạo mới. Ngân sách đã tạo giữ
                nguyên kỳ cũ.
              </p>
            </div>
            <Field label="Giao diện">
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
            <p className="text-xs text-muted">Hai cài đặt này chỉ lưu trên trình duyệt đang dùng.</p>
          </Card>
        </Section>
        <ConsentSetting />
        <Section title="Dữ liệu">
          <Card className="p-2">
            <LinkRow href="/settings/import" icon={<FileUp />} label="Nhập từ file" hint="Chuyển giao dịch từ app khác hoặc bảng tính vào đây" />
            <LinkRow href="/settings/export" icon={<Download />} label="Xuất ra file" hint="Tải giao dịch về dạng Excel hoặc CSV" />
          </Card>
        </Section>
      </div>
    </>
  )
}
