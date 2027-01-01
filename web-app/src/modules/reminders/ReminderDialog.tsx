"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { useBudgets } from "@/modules/budgets"
import { isShared, useWallets } from "@/modules/wallets"
import { DeleteButton, FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { useMonthStart } from "@/shared/lib/monthStart"
import { currentMonth, dayKey } from "@/shared/utils/month"
import { ReminderType, useCreateReminder, useDeleteReminder, useUpdateReminder, type Reminder } from "./reminders.api"

const TYPES = [
  { value: String(ReminderType.Custom), label: "Tự đặt" },
  { value: String(ReminderType.Bill), label: "Hoá đơn" },
  { value: String(ReminderType.Budget), label: "Ngân sách" },
  { value: String(ReminderType.Goal), label: "Mục tiêu" },
]

const schema = z.object({
  title: z.string().trim().min(1, "Nhập việc cần nhắc.").max(255, "Tối đa 255 ký tự."),
  message: z.string(),
  type: z.string(),
  relatedId: z.string(),
  day: z.string().min(1, "Chọn ngày nhắc."),
  time: z.string().min(1, "Chọn giờ nhắc."),
})

const timeOf = (date: Date) => `${String(date.getHours()).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`

/** 9 giờ sáng của ngày được gợi ý; ngày đó qua rồi thì lấy sáng mai. */
function defaultTime(day?: string): Date {
  const suggested = day && new Date(`${day}T09:00:00`)
  if (suggested && suggested > new Date()) return suggested
  const tomorrow = new Date()
  tomorrow.setDate(tomorrow.getDate() + 1)
  tomorrow.setHours(9, 0, 0, 0)
  return tomorrow
}

function DeleteReminder({ reminder, onDone }: { reminder: Reminder; onDone: () => void }) {
  return <DeleteButton question="Xoá nhắc nhở này?" done="Đã xoá nhắc nhở." remove={useDeleteReminder(reminder.id)} onDone={onDone} />
}

export function ReminderDialog({
  existing,
  initialTitle = "",
  initialDay,
  onClose,
}: {
  existing?: Reminder
  initialTitle?: string
  initialDay?: string
  onClose: () => void
}) {
  const create = useCreateReminder()
  const update = useUpdateReminder()
  const save = existing ? update : create
  const [id] = useState(() => crypto.randomUUID())
  const [openedAt] = useState(() => (existing ? new Date(existing.remindAt) : defaultTime(initialDay)))
  const { data: budgets } = useBudgets(currentMonth(useMonthStart()))
  const { data: wallets } = useWallets()

  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      title: existing?.title ?? initialTitle,
      message: existing?.message ?? "",
      type: String(existing?.reminderType ?? ReminderType.Custom),
      relatedId: existing?.relatedId ?? "",
      day: dayKey(openedAt),
      time: timeOf(openedAt),
    },
  })
  const { errors, isDirty } = formState
  const type = Number(useWatch({ control, name: "type" }))
  const related =
    type === ReminderType.Budget
      ? budgets?.map((budget) => ({ id: budget.id, name: budget.name }))
      : type === ReminderType.Goal
        ? wallets?.filter((wallet) => !isShared(wallet) && wallet.targetAmount != null)
        : undefined

  const submit = handleSubmit((form) => {
    const common = { title: form.title, message: form.message.trim(), remindAt: new Date(`${form.day}T${form.time}`).toISOString() }
    const done = {
      onSuccess: () => {
        toast.success(existing ? "Đã lưu thay đổi." : "Đã tạo nhắc nhở.")
        onClose()
      },
    }
    if (existing) update.mutate({ id: existing.id, input: common }, done)
    else create.mutate({ id, ...common, reminderType: Number(form.type), relatedId: form.relatedId || undefined }, done)
  })

  return (
    <FormDialog title={existing ? "Sửa nhắc nhở" : "Nhắc nhở mới"} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error}
        pending={save.isPending}
        disabled={!!existing && !isDirty}
        extra={existing && <DeleteReminder reminder={existing} onDone={onClose} />}
      >
        <Field label="Nhắc việc gì" error={errors.title?.message}>
          {(props) => <Input {...props} {...register("title")} autoFocus placeholder="Ví dụ: Đóng tiền nhà" />}
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="Ngày nhắc" error={errors.day?.message}>
            {(props) => <Input type="date" {...props} {...register("day")} />}
          </Field>
          <Field label="Giờ nhắc" error={errors.time?.message}>
            {(props) => <Input type="time" {...props} {...register("time")} />}
          </Field>
        </div>
        {/* API không cho đổi loại và mục gắn kèm của nhắc nhở đã tạo. */}
        {existing ? (
          <p className="text-xs text-muted">{[existing.reminderTypeName, existing.relatedName].filter(Boolean).join(" • ")}</p>
        ) : (
          <Segmented label="Loại nhắc nhở" options={TYPES} value={String(type)} field={register("type", { onChange: () => setValue("relatedId", "") })} />
        )}
        {!existing && related && (
          <Field label={type === ReminderType.Budget ? "Ngân sách liên quan" : "Mục tiêu liên quan"}>
            {(props) => (
              <Select {...props} {...register("relatedId")}>
                <option value="">Không gắn</option>
                {related.map((item) => (
                  <option key={item.id} value={item.id}>
                    {item.name}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
        <Field label="Ghi chú">{(props) => <Input {...props} {...register("message")} />}</Field>
        <p className="text-xs text-muted">Trình duyệt không hiện thông báo. Điện thoại đã đăng nhập app sẽ báo đúng giờ.</p>
      </FormLayout>
    </FormDialog>
  )
}
