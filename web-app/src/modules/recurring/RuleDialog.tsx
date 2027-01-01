"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { useCategories, useCategoryOptions, type Category } from "@/modules/categories"
import { isShared, useWallets, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { DeleteButton, FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { LoadError, Skeleton } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { isDebt, TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { guessCurrency } from "@/shared/utils/currency"
import { dayKey } from "@/shared/utils/month"
import { systemName } from "@/shared/utils/systemNames"
import { FREQUENCIES, isMonthBased, useCreateRule, useDeleteRule, useUpdateRule, type RecurringRule } from "./recurring.api"

const TABS = [
  { value: "expense", label: t("Khoản chi", "Expense") },
  { value: "income", label: t("Khoản thu", "Income") },
  { value: "debt", label: t("Vay/Nợ", "Debt") },
]
const tabOf = (type: number) => (type === TransactionType.Income ? "income" : isDebt(type) ? "debt" : "expense")

const base = {
  description: z.string().trim().min(1, t("Nhập nội dung.", "Enter a description.")).max(255, t("Nội dung tối đa 255 ký tự.", "Description can't be longer than 255 characters.")),
  amount: z.string().refine((value) => Number(value) > 0, t("Nhập số tiền lớn hơn 0.", "Enter an amount greater than 0.")),
  frequency: z.string(),
}

const createSchema = z
  .object({
    ...base,
    tab: z.string(),
    categoryId: z.string().min(1, t("Chọn danh mục.", "Choose a category.")),
    walletId: z.string().min(1, t("Chọn ví.", "Choose a wallet.")),
    start: z.string().min(1, t("Chọn ngày bắt đầu.", "Choose a start date.")),
    end: z.string(),
  })
  .refine((form) => !form.end || form.end >= form.start, { path: ["end"], message: t("Ngày kết thúc phải từ ngày bắt đầu trở đi.", "End date can't be before the start date.") })

const editSchema = z.object({ ...base, dayOfMonth: z.string() })

const FrequencyOptions = () =>
  FREQUENCIES.map((item) => (
    <option key={item.value} value={item.value}>
      {item.label}
    </option>
  ))

/** 0 giờ ở máy người dùng, để hạn trả rơi đúng ngày họ chọn. */
const localMidnight = (day: string) => new Date(`${day}T00:00:00`).toISOString()

function CreateForm({ isBill, wallets, categories, onDone }: { isBill: boolean; wallets: Wallet[]; categories: Category[]; onDone: () => void }) {
  const create = useCreateRule()
  const [id] = useState(() => crypto.randomUUID())
  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(createSchema),
    defaultValues: {
      tab: "expense",
      description: "",
      amount: "",
      frequency: "4",
      categoryId: "",
      walletId: (wallets.find((w) => w.isDefault) ?? wallets[0])?.id ?? "",
      start: dayKey(new Date()),
      end: "",
    },
  })
  const { errors } = formState
  const [tab, walletId, categoryId] = useWatch({ control, name: ["tab", "walletId", "categoryId"] })
  const wallet = wallets.find((w) => w.id === walletId)
  const toOptions = useCategoryOptions()
  const options = toOptions(categories.filter((c) => tabOf(c.transactionType) === tab && !wallet?.hiddenCategoryIds.includes(c.id)))

  if (wallets.length === 0) return <p className="p-6 text-sm text-muted">{t("Chưa có ví nào để ghi vào. Hãy tạo ví ở trang Ví trước.", "You don't have a wallet yet. Please create one on the Wallets page first.")}</p>

  const submit = handleSubmit((form) =>
    create.mutate(
      {
        id,
        description: form.description,
        amount: Number(form.amount),
        categoryId: form.categoryId,
        walletId: form.walletId,
        // Lấy từ danh mục: tab Vay/Nợ gồm cả tiền vào lẫn tiền ra.
        transactionType: categories.find((c) => c.id === form.categoryId)?.transactionType ?? TransactionType.Expense,
        isBill,
        frequency: Number(form.frequency),
        startDate: localMidnight(form.start),
        endDate: form.end ? localMidnight(form.end) : undefined,
      },
      {
        onSuccess: () => {
          toast.success(isBill ? t("Đã tạo hoá đơn.", "Bill created.") : t("Đã tạo giao dịch định kỳ.", "Recurring transaction created."))
          onDone()
        },
      },
    ),
  )

  return (
    <FormLayout onSubmit={submit} error={create.error} pending={create.isPending}>
      {!isBill && (
        <Segmented label={t("Loại giao dịch", "Transaction type")} options={TABS} value={tab} field={register("tab", { onChange: () => setValue("categoryId", "") })} />
      )}
      <Field label={isBill ? t("Tên hoá đơn", "Bill name") : t("Nội dung", "Reference")} error={errors.description?.message}>
        {(props) => <Input {...props} {...register("description")} autoFocus placeholder={isBill ? t("Ví dụ: Tiền điện", "For example: Electricity") : t("Ví dụ: Tiền nhà hằng tháng", "For example: Monthly rent")} />}
      </Field>
      <AmountField control={control} name="amount" label={t("Số tiền mỗi kỳ", "Amount each time")} currency={wallet?.currency ?? guessCurrency()} error={errors.amount?.message} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label={t("Danh mục", "Category")} error={errors.categoryId?.message}>
          {(props) => (
            <Select {...props} {...register("categoryId")}>
              <option value="">{t("Chọn danh mục", "Choose a category")}</option>
              {options.map((option) => (
                <option key={option.id} value={option.id}>
                  {option.label}
                </option>
              ))}
            </Select>
          )}
        </Field>
        <Field label={t("Ví", "Wallet")} error={errors.walletId?.message}>
          {(props) => (
            <Select
              {...props}
              {...register("walletId", {
                onChange: (event) => {
                  const next = wallets.find((w) => w.id === event.target.value)
                  if (next?.hiddenCategoryIds.includes(categoryId)) setValue("categoryId", "")
                },
              })}
            >
              {wallets.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                  {item.currency !== "VND" && ` (${item.currency})`}
                </option>
              ))}
            </Select>
          )}
        </Field>
      </div>
      <Field label={t("Lặp lại", "Repeat")}>
        {(props) => (
          <Select {...props} {...register("frequency")}>
            <FrequencyOptions />
          </Select>
        )}
      </Field>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label={isBill ? t("Hạn trả đầu tiên", "First due date") : t("Bắt đầu từ", "Starts on")} error={errors.start?.message}>
          {(props) => <Input type="date" {...props} {...register("start")} />}
        </Field>
        <Field label={t("Kết thúc (có thể bỏ trống)", "Ends on (optional)")} error={errors.end?.message}>
          {(props) => <Input type="date" {...props} {...register("end")} />}
        </Field>
      </div>
      <p className="text-xs text-muted">
        {isBill
          ? t("Số tiền sửa được mỗi lần trả. Hoá đơn chỉ ghi vào sổ khi bạn bấm Trả.", "You can change the amount each time you pay. Bills are only recorded when you click Pay.")
          : t("Tới hạn là hệ thống tự ghi giao dịch này vào ví, kể cả khi bạn không mở web.", "When due, this is recorded in the wallet automatically, even if the website isn't open.")}
      </p>
    </FormLayout>
  )
}

function DeleteRule({ rule, onDone }: { rule: RecurringRule; onDone: () => void }) {
  const remove = useDeleteRule()
  return (
    <DeleteButton
      question={t("Xoá quy tắc này? Các giao dịch đã ghi trước đó vẫn được giữ lại.", "Delete this rule? Transactions already recorded are kept.")}
      done={t("Đã xoá giao dịch định kỳ.", "Recurring transaction deleted.")}
      remove={{ isPending: remove.isPending, mutate: (_, options) => remove.mutate(rule.id, options) }}
      onDone={onDone}
    />
  )
}

function EditForm({ rule, onDone }: { rule: RecurringRule; onDone: () => void }) {
  const update = useUpdateRule()
  const { control, register, handleSubmit, formState } = useForm({
    resolver: zodResolver(editSchema),
    defaultValues: {
      description: rule.description,
      amount: String(rule.amount),
      frequency: String(rule.frequency),
      dayOfMonth: String(rule.dayOfMonth ?? new Date(rule.nextRunDate).getDate()),
    },
  })
  const { errors, isDirty, dirtyFields } = formState
  const monthly = isMonthBased(Number(useWatch({ control, name: "frequency" })))

  const submit = handleSubmit((form) =>
    update.mutate(
      {
        id: rule.id,
        input: {
          description: form.description,
          amount: Number(form.amount),
          frequency: Number(form.frequency),
          // Gửi ngày trả là kỳ đang chờ dời theo, nên chỉ gửi khi người dùng đổi hoặc trước đó chưa có.
          dayOfMonth: monthly && (dirtyFields.dayOfMonth || !rule.dayOfMonth) ? Number(form.dayOfMonth) : undefined,
        },
      },
      {
        onSuccess: () => {
          toast.success(t("Đã lưu thay đổi.", "Changes saved."))
          onDone()
        },
      },
    ),
  )

  return (
    <FormLayout
      onSubmit={submit}
      error={update.error}
      pending={update.isPending}
      disabled={!isDirty}
      // Hoá đơn xoá ở nút ba chấm của nó.
      extra={!rule.isBill && <DeleteRule rule={rule} onDone={onDone} />}
    >
      <Field label={rule.isBill ? t("Tên hoá đơn", "Bill name") : t("Nội dung", "Reference")} error={errors.description?.message}>
        {(props) => <Input {...props} {...register("description")} />}
      </Field>
      <AmountField control={control} name="amount" label={t("Số tiền mỗi kỳ", "Amount each time")} currency={rule.walletCurrency ?? guessCurrency()} error={errors.amount?.message} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label={t("Lặp lại", "Repeat")}>
          {(props) => (
            <Select {...props} {...register("frequency")}>
              <FrequencyOptions />
            </Select>
          )}
        </Field>
        {monthly && (
          <Field label={rule.isBill ? t("Ngày trả trong tháng", "Due day of the month") : t("Ngày trong tháng", "Day of the month")}>
            {(props) => (
              <Select {...props} {...register("dayOfMonth")}>
                {Array.from({ length: 31 }, (_, index) => (
                  <option key={index} value={index + 1}>{t(`Ngày ${index + 1}`, en`Day ${index + 1}`)}</option>
                ))}
              </Select>
            )}
          </Field>
        )}
      </div>
      <p className="text-xs text-muted">{t(`${[rule.categoryName, rule.walletName].filter(Boolean).join(" • ")}. Danh mục và ví không đổi được; muốn đổi thì xoá rồi tạo lại.`, en`${[systemName(rule.categoryName ?? ""), rule.walletName].filter(Boolean).join(" • ")}. The category and wallet can't be changed. To change them, delete this and create a new one.`)}</p>
    </FormLayout>
  )
}

export function RuleDialog({ isBill, existing, onClose }: { isBill: boolean; existing?: RecurringRule; onClose: () => void }) {
  const walletQuery = useWallets()
  const categoryQuery = useCategories()
  const error = walletQuery.error ?? categoryQuery.error

  return (
    <FormDialog
      title={isBill ? (existing ? t("Sửa hoá đơn", "Edit bill") : t("Thêm hoá đơn", "Add bill")) : existing ? t("Sửa giao dịch định kỳ", "Edit recurring transaction") : t("Thêm giao dịch định kỳ", "Add recurring transaction")}
      onClose={onClose}
    >
      {existing ? (
        <EditForm rule={existing} onDone={onClose} />
      ) : walletQuery.data && categoryQuery.data ? (
        <CreateForm
          isBill={isBill}
          wallets={walletQuery.data.filter((w) => !isShared(w) && w.isActive)}
          categories={ownCategories(categoryQuery.data, walletQuery.data)}
          onDone={onClose}
        />
      ) : (
        <div className="p-5">
          {error ? (
            <LoadError
              error={error}
              onRetry={() => {
                void walletQuery.refetch()
                void categoryQuery.refetch()
              }}
            />
          ) : (
            <Skeleton />
          )}
        </div>
      )}
    </FormDialog>
  )
}

/** API trả cả danh mục riêng của người chia sẻ ví; ở đây chỉ dùng danh mục của mình. */
function ownCategories(categories: Category[], wallets: Wallet[]) {
  const me = wallets.find((w) => !isShared(w))?.customerId
  return categories.filter((c) => c.isActive && (c.isSystem || c.customerId === me))
}
