"use client"

import { useWallets } from "@/modules/wallets"
import { MonthNav, useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, QueryView } from "@/shared/components/states"
import { en, language, LOCALE, plural, t } from "@/shared/lib/i18n"
import { Select } from "@/shared/ui/field"
import { cn } from "@/shared/utils/cn"
import { formatCompact, formatMoney, formatSigned } from "@/shared/utils/money"
import { dayEnd, dayKey, dayStart, formatDay, monthDays, monthKey, parseMonth } from "@/shared/utils/month"
import { BackToLedger } from "./BackToLedger"
import { SearchResults } from "./SearchResults"
import { useCalendar, type CalendarDay } from "./search.api"

const weekday = new Intl.DateTimeFormat(LOCALE, { weekday: "short" })
// 1/1/2024 là thứ Hai.
const WEEKDAYS =
  language === "vi" ? ["T2", "T3", "T4", "T5", "T6", "T7", "CN"] : Array.from({ length: 7 }, (_, index) => weekday.format(new Date(2024, 0, 1 + index)))

const toneOf = (net: number) => (net === 0 ? "text-muted" : net > 0 ? "text-income" : "text-expense")

function DayCell({ day, info, currency, selected, onSelect }: { day: string; info?: CalendarDay; currency: string; selected: boolean; onSelect: () => void }) {
  const net = info?.net
  return (
    <button
      type="button"
      aria-pressed={selected}
      aria-label={[
        formatDay(day),
        info ? t(`${info.transactionCount} giao dịch`, en`${plural(info.transactionCount, "transaction")}`) : t("không có giao dịch", "no transactions"),
        net != null && formatSigned(net, currency, net > 0),
      ].filter(Boolean).join(", ")}
      onClick={onSelect}
      className={cn(
        "flex h-14 min-w-0 flex-col items-center justify-between rounded-lg border border-transparent py-1.5 hover:bg-subtle sm:h-18",
        selected && "border-primary bg-primary/10 hover:bg-primary/10",
      )}
    >
      <span className={cn("text-sm font-medium", day === dayKey(new Date()) && "font-bold text-primary")}>{Number(day.slice(8))}</span>
      {net != null ? (
        <span className={cn("max-w-full truncate text-[11px] font-bold sm:text-xs", toneOf(net))}>{formatCompact(net)}</span>
      ) : (
        // Ngày chỉ có khoản ở loại tiền khác.
        info && <span className="mb-1 size-1.5 rounded-full bg-muted" />
      )}
    </button>
  )
}

export function CalendarPage() {
  const { params, set } = useUrlFilters()
  // Lịch luôn là tháng trên lịch, kể cả khi người dùng đặt tháng bắt đầu từ ngày 25.
  const month = parseMonth(params.get("month"), 1)
  const walletId = params.get("walletId")
  const { data: wallets } = useWallets()
  const query = useCalendar(month, walletId)

  const { blanks, days } = monthDays(month)
  const today = dayKey(new Date())
  const picked = params.get("day")
  const selected = days.find((day) => day === picked) ?? days.find((day) => day === today) ?? days[0]

  return (
    <>
      <BackToLedger query={`?month=${monthKey(month)}${walletId ? `&walletId=${walletId}` : ""}`} />
      <PageHeader title={t("Lịch giao dịch", "Transaction calendar")}>
        <Select
          aria-label={t("Lọc theo ví", "Filter by wallet")}
          className="w-auto max-w-56"
          value={walletId ?? ""}
          onChange={(event) => set({ walletId: event.target.value || null, page: null })}
        >
          <option value="">{t("Tất cả ví của tôi", "All my wallets")}</option>
          {wallets?.map((wallet) => (
            <option key={wallet.id} value={wallet.id}>
              {wallet.name}
            </option>
          ))}
        </Select>
        <MonthNav month={month} onChange={(key) => set({ month: key, day: null, page: null })} />
      </PageHeader>

      <div className="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_26rem]">
        <Card className="p-3 sm:p-5">
          <QueryView query={query} rows={6}>
            {(calendar) => (
              <>
                <div className="grid grid-cols-7 gap-1">
                  {WEEKDAYS.map((name) => (
                    <span key={name} className="pb-1 text-center text-xs text-muted">
                      {name}
                    </span>
                  ))}
                  {Array.from({ length: blanks }, (_, index) => (
                    <span key={index} />
                  ))}
                  {days.map((day) => (
                    <DayCell
                      key={day}
                      day={day}
                      info={calendar.days.find((item) => item.date === day)}
                      currency={calendar.currency}
                      selected={day === selected}
                      onSelect={() => set({ day, page: null })}
                    />
                  ))}
                </div>
                {calendar.hasOtherCurrency && (
                  <p className="mt-3 text-xs text-muted">{t(`Ô ngày chỉ hiện số bằng ${calendar.currency}. Bấm vào ngày để xem đủ các khoản.`, en`Each day only shows ${calendar.currency} amounts. Click a day to see everything.`)}</p>
                )}
              </>
            )}
          </QueryView>
        </Card>
        <div className="flex min-w-0 flex-col gap-3">
          {query.data && <DaySummary info={query.data.days.find((item) => item.date === selected)} currency={query.data.currency} />}
          <SearchResults
            filter={{ walletId, startDate: dayStart(selected), endDate: dayEnd(selected) }}
            empty={t(`Không có giao dịch trong ngày ${formatDay(selected)}.`, en`No transactions on ${formatDay(selected)}.`)}
          />
        </div>
      </div>
    </>
  )
}

function DaySummary({ info, currency }: { info?: CalendarDay; currency: string }) {
  if (!info || (info.net == null && info.endBalance == null)) return null
  return (
    <Card>
      <dl className="flex flex-col gap-2 text-sm">
        {info.net != null && (
          <div className="flex justify-between gap-3">
            <dt className="text-muted">{t("Chênh lệch trong ngày", "Net for the day")}</dt>
            <dd className={cn("font-bold", toneOf(info.net))}>{formatSigned(info.net, currency, info.net > 0)}</dd>
          </div>
        )}
        {info.endBalance != null && (
          <div className="flex justify-between gap-3">
            <dt className="text-muted">{t("Số dư cuối ngày", "End-of-day balance")}</dt>
            <dd className="font-bold">{formatMoney(info.endBalance, currency)}</dd>
          </div>
        )}
      </dl>
    </Card>
  )
}
