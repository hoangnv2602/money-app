"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { useBudgets } from "@/modules/budgets"
import { isShared, useWallets } from "@/modules/wallets"
import { DeleteButton, FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { t } from "@/shared/lib/i18n"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { useMonthStart } from "@/shared/lib/monthStart"
import { currentMonth, dayKey } from "@/shared/utils/month"
import { ReminderType, useCreateReminder, useDeleteReminder, useUpdateReminder, type Reminder } from "./reminders.api"

const TYPES = [
  { value: String(ReminderType.Custom), label: t("Tự đặt", "Custom") },
  { value: String(ReminderType.Bill), label: t("Hoá đơn", "Bill") },
  { value: String(ReminderType.Budget), label: t("Ngân sách", "Budget") },
  { value: String(ReminderType.Goal), label: t("Mục tiêu", "Goal") },
]

const schema = z.object({
  title: z.string().trim().min(1, t("Nhập việc cần nhắc.", "Enter what to be reminded of.")).max(255, t("Tối đa 255 ký tự.", "255 characters at most.")),
  message: z.string(),
  type: z.string(),
  relatedId: z.string(),
  day: z.string().min(1, t("Chọn ngày nhắc.", "Choose a date.")),
  time: z.string().min(1, t("Chọn giờ nhắc.", "Choose a time.")),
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
  return <DeleteButton question={t("Xoá nhắc nhở này?", "Delete this reminder?")} done={t("Đã xoá nhắc nhở.", "Reminder deleted.")} remove={useDeleteReminder(reminder.id)} onDone={onDone} />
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
        toast.success(existing ? t("Đã lưu thay đổi.", "Changes saved.") : t("Đã tạo nhắc nhở.", "Reminder created."))
        onClose()
      },
    }
    if (existing) update.mutate({ id: existing.id, input: common }, done)
    else create.mutate({ id, ...common, reminderType: Number(form.type), relatedId: form.relatedId || undefined }, done)
  })

  return (
    <FormDialog title={existing ? t("Sửa nhắc nhở", "Edit reminder") : t("Nhắc nhở mới", "New reminder")} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error}
        pending={save.isPending}
        disabled={!!existing && !isDirty}
        extra={existing && <DeleteReminder reminder={existing} onDone={onClose} />}
      >
        <Field label={t("Nhắc việc gì", "Remind me to")} error={errors.title?.message}>
          {(props) => <Input {...props} {...register("title")} autoFocus placeholder={t("Ví dụ: Đóng tiền nhà", "For example: Pay rent")} />}
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label={t("Ngày nhắc", "Date")} error={errors.day?.message}>
            {(props) => <Input type="date" {...props} {...register("day")} />}
          </Field>
          <Field label={t("Giờ nhắc", "Time")} error={errors.time?.message}>
            {(props) => <Input type="time" {...props} {...register("time")} />}
          </Field>
        </div>
        {/* API không cho đổi loại và mục gắn kèm của nhắc nhở đã tạo. */}
        {existing ? (
          <p className="text-xs text-muted">{[existing.reminderTypeName, existing.relatedName].filter(Boolean).join(" • ")}</p>
        ) : (
          <Segmented label={t("Loại nhắc nhở", "Reminder type")} options={TYPES} value={String(type)} field={register("type", { onChange: () => setValue("relatedId", "") })} />
        )}
        {!existing && related && (
          <Field label={type === ReminderType.Budget ? t("Ngân sách liên quan", "Related budget") : t("Mục tiêu liên quan", "Related goal")}>
            {(props) => (
              <Select {...props} {...register("relatedId")}>
                <option value="">{t("Không gắn", "None")}</option>
                {related.map((item) => (
                  <option key={item.id} value={item.id}>
                    {item.name}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
        <Field label={t("Ghi chú", "Note")}>{(props) => <Input {...props} {...register("message")} />}</Field>
        <p className="text-xs text-muted">{t("Trình duyệt không hiện thông báo. Điện thoại đã đăng nhập app sẽ báo đúng giờ.", "Browsers don't show notifications. Phones logged in to the app will notify you on time.")}</p>
      </FormLayout>
    </FormDialog>
  )
}
