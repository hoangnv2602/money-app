"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { isShared, useWallets } from "@/modules/wallets"
import { DeleteButton, FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { NO_DATE, NO_ID } from "@/shared/lib/clearValues"
import { Field, Input, Select } from "@/shared/ui/field"
import { dayKey } from "@/shared/utils/month"
import { dayOf, useDeleteEvent, useSaveEvent, type Event } from "./events.api"

const schema = z
  .object({
    name: z.string().trim().min(1, "Nhập tên sự kiện.").max(100, "Tên sự kiện tối đa 100 ký tự."),
    start: z.string().min(1, "Chọn ngày bắt đầu."),
    end: z.string(),
    walletId: z.string(),
  })
  .refine((form) => !form.end || form.end >= form.start, { path: ["end"], message: "Ngày kết thúc phải từ ngày bắt đầu trở đi." })

function DeleteEvent({ event, onDone }: { event: Event; onDone: () => void }) {
  return (
    <DeleteButton
      question="Xoá sự kiện này? Các giao dịch của nó vẫn còn nguyên trong sổ."
      done="Đã xoá sự kiện."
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
          toast.success(existing ? "Đã lưu thay đổi." : "Đã tạo sự kiện.")
          onClose()
        },
      },
    ),
  )

  return (
    <FormDialog title={existing ? "Sửa sự kiện" : "Sự kiện mới"} onClose={onClose}>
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
        <Field label="Tên sự kiện" error={errors.name?.message}>
          {(props) => <Input {...props} {...register("name")} autoFocus placeholder="Ví dụ: Du lịch Đà Nẵng" />}
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="Ngày bắt đầu" error={errors.start?.message}>
            {(props) => <Input type="date" {...props} {...register("start")} />}
          </Field>
          <Field label="Ngày kết thúc (có thể bỏ trống)" error={errors.end?.message}>
            {(props) => <Input type="date" {...props} {...register("end")} />}
          </Field>
        </div>
        {own && (
          <Field label="Ví áp dụng">
            {(props) => (
              <Select {...props} {...register("walletId")}>
                <option value="">Tất cả ví của tôi</option>
                {own.map((wallet) => (
                  <option key={wallet.id} value={wallet.id}>
                    {wallet.name}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
      </FormLayout>
    </FormDialog>
  )
}
