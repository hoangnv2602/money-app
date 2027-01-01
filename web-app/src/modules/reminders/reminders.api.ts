"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { useWrite } from "@/shared/lib/useWrite"

/** Trùng số với `ReminderType` bên api/. */
export const ReminderType = { Budget: 1, Bill: 2, Goal: 3, Recurring: 4, Custom: 5 } as const

export interface Reminder {
  id: string
  title: string
  message?: string | null
  reminderType: number
  reminderTypeName: string
  relatedId?: string | null
  relatedName?: string | null
  remindAt: string
  isOverdue: boolean
  /** Đã đánh dấu xong. */
  isSent: boolean
  isActive: boolean
}

export const useReminders = () => useQuery({ queryKey: ["reminders"], queryFn: () => http.get<Reminder[]>("/reminders") })

export interface CreateReminderInput {
  id: string
  title: string
  message: string
  reminderType: number
  relatedId?: string
  remindAt: string
}

export const useCreateReminder = () => useWrite((input: CreateReminderInput) => http.post<Reminder>("/reminders", input))
export const useUpdateReminder = () =>
  useWrite(({ id, input }: { id: string; input: { title?: string; message?: string; remindAt?: string; isSent?: boolean } }) =>
    http.put<Reminder>(`/reminders/${id}`, input),
  )
export const useDeleteReminder = (id: string) => useWrite<void, unknown>(() => http.delete(`/reminders/${id}`))
