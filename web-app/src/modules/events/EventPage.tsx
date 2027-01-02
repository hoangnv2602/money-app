"use client"

import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { useState, type ReactNode } from "react"
import { canWrite, useWallets } from "@/modules/wallets"
import { EditButton, Toggle } from "@/shared/components/FormDialog"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { EventDialog } from "./EventDialog"
import { eventDates, eventOwner, isFinished, useEvents, type Event } from "./events.api"
import { EventTotals } from "./EventsPage"
import { setTravelEvent, useTravelEvent } from "./travelMode"

/** `children` là danh sách giao dịch, do trang ghép vào: form giao dịch đã cần tới module này. */
export function EventPage({ id, children }: { id: string; children: ReactNode }) {
  const query = useEvents()
  const { data: wallets } = useWallets()
  const router = useRouter()
  const travel = useTravelEvent()
  const [editing, setEditing] = useState<Event | null>(null)

  return (
    <>
      <Link href="/events" className="mb-3 inline-flex items-center gap-1.5 text-sm text-muted hover:text-foreground">
        <ArrowLeft className="size-4" /> {t("Sự kiện", "Events")}
      </Link>
      <QueryView query={query}>
        {(events) => {
          const event = events.find((item) => item.id === id)
          if (!event) {
            return (
              <Card>
                <Empty>{t("Không tìm thấy sự kiện này. Có thể nó đã bị xoá.", "Event not found. It may have been deleted.")}</Empty>
              </Card>
            )
          }
          const wallet = wallets?.find((item) => item.id === event.walletId)
          return (
            <>
              <PageHeader title={event.name}>
                {event.ownerName == null && <EditButton label={t("Sửa sự kiện", "Edit event")} onClick={() => setEditing(event)} />}
              </PageHeader>
              <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
                <div className="min-w-0">{children}</div>
                <Card className="order-first flex flex-col gap-3 lg:sticky lg:top-8 lg:order-last">
                  <p className="text-sm text-muted">
                    {eventDates(event)}
                    {wallet && <span className="block">{t(`Ví ${wallet.name}`, en`${wallet.name} wallet`)}</span>}
                    {eventOwner(event) && <span className="block">{eventOwner(event)}</span>}
                  </p>
                  <EventTotals eventId={event.id} />
                  <p className="text-xs text-muted">{t("Khoản ghi trước cho những ngày tới chưa tính vào tổng.", "Transactions dated in the future aren't counted in the totals yet.")}</p>
                  {!isFinished(event) && (wallet ? canWrite(wallet) : event.ownerName == null) && (
                    <div className="border-t pt-3">
                      <Toggle
                        label={t("Chế độ du lịch", "Travel mode")}
                        hint={t("Giao dịch mới ghi trên trình duyệt này tự vào sự kiện, cho tới khi bạn tắt hoặc sự kiện kết thúc.", "New transactions recorded in this browser go into this event until you turn this off or the event ends.")}
                        checked={travel?.id === event.id}
                        onChange={(change) => setTravelEvent(change.target.checked ? event.id : null)}
                      />
                    </div>
                  )}
                </Card>
              </div>
            </>
          )
        }}
      </QueryView>
      {/* Nằm ngoài danh sách: xoá xong là danh sách tải lại, để bên trong thì hộp thoại mất trước khi kịp chuyển trang. */}
      {editing && <EventDialog existing={editing} onClose={() => setEditing(null)} onDeleted={() => router.replace("/events")} />}
    </>
  )
}
