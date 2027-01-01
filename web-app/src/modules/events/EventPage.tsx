"use client"

import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { useState, type ReactNode } from "react"
import { useWallets } from "@/modules/wallets"
import { EditButton, Toggle } from "@/shared/components/FormDialog"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { EventDialog } from "./EventDialog"
import { eventDates, isFinished, useEvents, type Event } from "./events.api"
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
        <ArrowLeft className="size-4" /> Sự kiện
      </Link>
      <QueryView query={query}>
        {(events) => {
          const event = events.find((item) => item.id === id)
          if (!event) {
            return (
              <Card>
                <Empty>Không tìm thấy sự kiện này. Có thể nó đã bị xoá.</Empty>
              </Card>
            )
          }
          const wallet = wallets?.find((item) => item.id === event.walletId)
          return (
            <>
              <PageHeader title={event.name}>
                <EditButton label="Sửa sự kiện" onClick={() => setEditing(event)} />
              </PageHeader>
              <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
                <div className="min-w-0">{children}</div>
                <Card className="order-first flex flex-col gap-3 lg:sticky lg:top-8 lg:order-last">
                  <p className="text-sm text-muted">
                    {eventDates(event)}
                    {wallet && <span className="block">Ví {wallet.name}</span>}
                  </p>
                  <EventTotals eventId={event.id} />
                  <p className="text-xs text-muted">Khoản ghi trước cho những ngày tới chưa tính vào tổng.</p>
                  {!isFinished(event) && (
                    <div className="border-t pt-3">
                      <Toggle
                        label="Chế độ du lịch"
                        hint="Giao dịch mới ghi trên trình duyệt này tự vào sự kiện, cho tới khi bạn tắt hoặc sự kiện kết thúc."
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
