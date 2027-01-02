"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { isShared, useWallets } from "@/modules/wallets"
import { DeleteButton, FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { NO_DATE, NO_ID } from "@/shared/lib/clearValues"
import { t } from "@/shared/lib/i18n"
import { Field, Input, Select } from "@/shared/ui/field"
import { dayKey } from "@/shared/utils/month"
import { dayOf, useDeleteEvent, useSaveEvent, type Event } from "./events.api"

const schema = z
  .object({
    name: z.string().trim().min(1, t("Nhập tên sự kiện.", "Enter an event name.")).max(100, t("Tên sự kiện tối đa 100 ký tự.", "Event name can't be longer than 100 characters.")),
    start: z.string().min(1, t("Chọn ngày bắt đầu.", "Choose a start date.")),
    end: z.string(),
    walletId: z.string(),
  })
  .refine((form) => !form.end || form.end >= form.start, { path: ["end"], message: t("Ngày kết thúc phải từ ngày bắt đầu trở đi.", "End date can't be before the start date.") })

function DeleteEvent({ event, onDone }: { event: Event; onDone: () => void }) {
  return (
    <DeleteButton
      question={t("Xoá sự kiện này? Các giao dịch của nó vẫn còn nguyên trong sổ.", "Delete this event? Its transactions stay in your books.")}
      done={t("Đã xoá sự kiện.", "Event deleted.")}
      remove={useDeleteEvent(event.id)}
      onDone={onDone}
    />
  )
}

export function EventDialog({ existing, onClose, onDeleted }: { existing?: Event; onClose: () => void; onDeleted?: () => void }) {
  const { data: wallets } = useWallets()
  const save = useSaveEvent()
  const [newId] = useState(() => crypto.randomUUID())
  const { register, handleSubmit, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      name: existing?.name ?? "",
      start: existing ? dayOf(existing.startDate) : dayKey(new Date()),
      end: existing?.endDate ? dayOf(existing.endDate) : "",
      walletId: existing?.walletId ?? "",
    },
  })
  const { errors, isDirty } = formState
  const own = wallets?.filter((w) => !isShared(w) && (w.isActive || w.id === existing?.walletId))

  const submit = handleSubmit((form) =>
    save.mutate(
      {
        id: existing?.id,
        newId,
        input: {
          name: form.name,
          startDate: `${form.start}T00:00:00Z`,
          endDate: form.end ? `${form.end}T00:00:00Z` : existing && NO_DATE,
          walletId: form.walletId || (existing && NO_ID),
        },
      },
      {
        onSuccess: () => {
          toast.success(existing ? t("Đã lưu thay đổi.", "Changes saved.") : t("Đã tạo sự kiện.", "Event created."))
          onClose()
        },
      },
    ),
  )

  return (
    <FormDialog title={existing ? t("Sửa sự kiện", "Edit event") : t("Sự kiện mới", "New event")} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error}
        pending={save.isPending}
        // Ví chưa tải xong thì ô ví đang trống; lưu lúc này là gỡ nhầm ví của sự kiện.
        disabled={!own || (!!existing && !isDirty)}
        extra={
          existing && (
            <DeleteEvent
              event={existing}
              onDone={() => {
                onClose()
                onDeleted?.()
              }}
            />
          )
        }
      >
        <Field label={t("Tên sự kiện", "Event name")} error={errors.name?.message}>
          {(props) => <Input {...props} {...register("name")} autoFocus placeholder={t("Ví dụ: Du lịch Đà Nẵng", "For example: Trip to Da Nang")} />}
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label={t("Ngày bắt đầu", "Start date")} error={errors.start?.message}>
            {(props) => <Input type="date" {...props} {...register("start")} />}
          </Field>
          <Field label={t("Ngày kết thúc (có thể bỏ trống)", "End date (optional)")} error={errors.end?.message}>
            {(props) => <Input type="date" {...props} {...register("end")} />}
          </Field>
        </div>
        {own && (
          <Field label={t("Ví áp dụng", "Applies to wallet")}>
            {(props) => (
              <Select {...props} {...register("walletId")}>
                <option value="">{t("Tất cả ví của tôi", "All my wallets")}</option>
                {own.map((wallet) => (
                  <option key={wallet.id} value={wallet.id}>
                    {wallet.name}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
        <p className="text-xs text-muted">{t("Ai dùng chung ví cũng thấy các sự kiện gắn với ví đó.", "People who share a wallet also see the events set to that wallet.")}</p>
      </FormLayout>
    </FormDialog>
  )
}
