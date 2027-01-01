"use client"

import { useEffect } from "react"
import { localSetting } from "@/shared/lib/localSetting"
import { isFinished, useEvents, type Event } from "./events.api"

const setting = localSetting("travel_event_id")

export const setTravelEvent = (id: string | null) => setting.set(id)

/** Sự kiện đang bật chế độ du lịch. Tự tắt khi nó kết thúc hoặc bị xoá, để khoản hằng ngày không lẫn vào chuyến đi. */
export function useTravelEvent(): Event | undefined {
  const id = setting.use()
  const { data: events } = useEvents()
  const event = events?.find((item) => item.id === id && !isFinished(item))
  const expired = !!id && !!events && !event

  useEffect(() => {
    if (expired) setTravelEvent(null)
  }, [expired])

  return event
}
