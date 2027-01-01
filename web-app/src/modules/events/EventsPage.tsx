"use client"

import { Luggage, Plus } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { CurrencyTotals } from "@/shared/components/CurrencyTotals"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView, Section } from "@/shared/components/states"
import { t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { EventDialog } from "./EventDialog"
import { eventDates, isFinished, useEvents, useEventTotals, type Event } from "./events.api"
import { useTravelEvent } from "./travelMode"

/** Tổng của một sự kiện. Tổng chưa về hoặc hỏng thì không được nói là chưa có giao dịch. */
export function EventTotals({ eventId }: { eventId: string }) {
  const query = useEventTotals()
  return (
    <QueryView query={query} rows={1}>
      {(all) => {
        const totals = all.find((item) => item.eventId === eventId)?.totals
        return totals ? (
          <CurrencyTotals totals={totals} incomeLabel={t("Đã thu", "Received")} expenseLabel={t("Đã chi", "Spent")} />
        ) : (
          <p className="text-sm text-muted">{t("Chưa có giao dịch", "No transactions yet")}</p>
        )
      }}
    </QueryView>
  )
}

const EventCard = ({ event, travelling }: { event: Event; travelling: boolean }) => (
  <li>
    <Link href={`/events/${event.id}`} className="flex h-full flex-col gap-3 rounded-2xl bg-card p-4 shadow-card transition hover:ring-2 hover:ring-primary/40">
      <span className="flex items-center gap-3">
        <span aria-hidden className="grid size-10 shrink-0 place-items-center rounded-xl bg-primary/10 text-primary">
          <Luggage className="size-5" />
        </span>
        <span className="min-w-0">
          <span className="block truncate font-medium">{event.name}</span>
          <span className="block text-xs text-muted">{eventDates(event)}</span>
          {travelling && <span className="block text-xs font-medium text-primary">{t("Chế độ du lịch đang bật", "Travel mode is on")}</span>}
        </span>
      </span>
      <EventTotals eventId={event.id} />
    </Link>
  </li>
)

export function EventsPage() {
  const query = useEvents()
  const travel = useTravelEvent()
  const [creating, setCreating] = useState(false)
  const add = (
    <Button className="h-11" onClick={() => setCreating(true)}>
      <Plus />{t(" Thêm sự kiện", " Add event")}
    </Button>
  )

  return (
    <>
      <PageHeader title={t("Sự kiện", "Events")}>{add}</PageHeader>
      <QueryView query={query}>
        {(events) =>
          events.length === 0 ? (
            <Card>
              <Empty>
                {t("Chưa có sự kiện nào. Sự kiện gom các khoản thu chi của một dịp riêng, như chuyến du lịch hay đám cưới, để biết dịp đó tốn bao nhiêu.", "No events yet. An event groups the income and spending of one occasion, such as a trip or a wedding, so you know what it cost.")}
              </Empty>
            </Card>
          ) : (
            <div className="flex flex-col gap-6">
              {[
                { title: t("Đang diễn ra", "Ongoing"), items: events.filter((event) => !isFinished(event)) },
                { title: t("Đã kết thúc", "Ended"), items: events.filter(isFinished) },
              ]
                .filter((group) => group.items.length > 0)
                .map((group) => (
                  <Section key={group.title} title={`${group.title} (${group.items.length})`}>
                    <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                      {group.items.map((event) => (
                        <EventCard key={event.id} event={event} travelling={event.id === travel?.id} />
                      ))}
                    </ul>
                  </Section>
                ))}
            </div>
          )
        }
      </QueryView>
      {creating && <EventDialog onClose={() => setCreating(false)} />}
    </>
  )
}
