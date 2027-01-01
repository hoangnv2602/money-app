"use client"

import { useQuery } from "@tanstack/react-query"
import type { CurrencyTotal } from "@/shared/components/CurrencyTotals"
import { http } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { useWrite } from "@/shared/lib/useWrite"
import { dayKey, formatDay } from "@/shared/utils/month"

export interface Event {
  id: string
  name: string
  /** Ngày lịch, ghi bằng 0 giờ UTC. */
  startDate: string
  endDate?: string | null
  /** Trống = mọi ví của mình. */
  walletId?: string | null
}

export const dayOf = (date: string) => date.slice(0, 10)
export const isFinished = (event: Event) => !!event.endDate && dayOf(event.endDate) < dayKey(new Date())
export const eventDates = ({ startDate, endDate }: Event) =>
  endDate ? `${formatDay(dayOf(startDate))} – ${formatDay(dayOf(endDate))}` : t(`Từ ${formatDay(dayOf(startDate))}`, en`From ${formatDay(dayOf(startDate))}`)

export const useEvents = () => useQuery({ queryKey: ["events"], queryFn: () => http.get<Event[]>("/events") })

export const useEventTotals = () =>
  useQuery({
    queryKey: ["events", "totals"],
    queryFn: () => http.get<{ eventId: string; totals: CurrencyTotal[] }[]>("/events/totals"),
  })

export interface EventInput {
  name: string
  startDate: string
  endDate?: string
  walletId?: string
}

/** `newId` sinh một lần lúc mở form, để bấm Lưu lại khi mạng chập chờn không ra hai sự kiện. */
export const useSaveEvent = () =>
  useWrite(({ id, newId, input }: { id?: string; newId: string; input: EventInput }) =>
    id ? http.put<Event>(`/events/${id}`, input) : http.post<Event>("/events", { id: newId, ...input }),
  )

export const useDeleteEvent = (id: string) => useWrite<void, unknown>(() => http.delete(`/events/${id}`))
