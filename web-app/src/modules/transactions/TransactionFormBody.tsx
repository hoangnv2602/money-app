"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { Copy } from "lucide-react"
import { useMemo, useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { ReceiptReader, type Receipt } from "@/modules/assistant"
import { useCategoryOptions, type Category } from "@/modules/categories"
import { acceptsWallet, isFinished, useEvents, useTravelEvent } from "@/modules/events"
import { canWrite, isShared, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { FormLayout, Toggle } from "@/shared/components/FormDialog"
import { NO_DATE, NO_ID } from "@/shared/lib/clearValues"
import { useConvert } from "@/shared/lib/exchangeRate"
import { errorMessage } from "@/shared/lib/http"
import { en, plural, t } from "@/shared/lib/i18n"
import { isDebt, TransactionType } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { guessCurrency } from "@/shared/utils/currency"
import { formatMoney } from "@/shared/utils/money"
import { dayKey, withDay } from "@/shared/utils/month"
import { CategoryHint } from "./CategoryHint"
import { CurrencyConverter } from "./CurrencyConverter"
import { DeleteTransaction } from "./DeleteTransaction"
import { PersonHint } from "./PersonHint"
import { NewPhotos, TransactionPhotos } from "./TransactionPhotos"
import { QuickEntryLine } from "./QuickEntryLine"
import { walletFor, type QuickEntry } from "./quickEntry"
import { transactionSchema, type Tab, type TransactionForm } from "./transaction.schema"
import { useSaveTransaction, type NewPhoto, type Transaction, type TransactionDraft } from "./transactions.api"

const TABS: { value: Tab; label: string }[] = [
  { value: "expense", label: t("Khoản chi", "Expense") },
  { value: "income", label: t("Khoản thu", "Income") },
  { value: "debt", label: t("Vay/Nợ", "Debt") },
]

const tabOf = (type: number): Tab => (type === TransactionType.Income ? "income" : isDebt(type) ? "debt" : "expense")

/** Bản sao ghi cho hôm nay, không mang theo ảnh và hạn trả. */
const draftFrom = (tx: Transaction): TransactionDraft => ({
  title: t("Sao chép giao dịch", "Copy transaction"),
  tab: tabOf(tx.transactionType),
  walletId: tx.walletId,
  categoryId: tx.categoryId ?? undefined,
  amount: tx.amount,
  note: tx.note ?? undefined,
  counterparty: tx.counterparty ?? undefined,
  excludeFromReport: tx.excludeFromReport,
  eventId: tx.eventId ?? undefined,
})

export function TransactionFormBody({
  existing,
  draft,
  wallets,
  categories,
  onDone,
  onCopy,
}: {
  existing?: Transaction
  draft?: TransactionDraft
  wallets: Wallet[]
  categories: Category[]
  onDone: () => void
  onCopy: (draft: TransactionDraft) => void
}) {
  // Ví đang ẩn vẫn phải có mặt khi sửa giao dịch của chính nó, không thì ô chọn ví ra trống.
  const usable = wallets.filter((w) => canWrite(w) && (w.isActive || w.id === existing?.walletId))
  const travel = useTravelEvent()
  const initialWallet =
    // Chế độ du lịch có ví riêng thì vào luôn ví đó: để ở ví mặc định thì khoản này lặng lẽ đứng ngoài chuyến đi.
    usable.find((w) => w.id === (existing?.walletId ?? draft?.walletId ?? travel?.walletId)) ?? usable.find((w) => w.isDefault) ?? usable[0]

  const save = useSaveTransaction()
  const [newId] = useState(() => crypto.randomUUID())
  const [photos, setPhotos] = useState<NewPhoto[]>([])
  const [openedAt] = useState(() => new Date(existing?.transactionDate ?? draft?.date ?? Date.now()))

  const travelId = !existing && travel && initialWallet && acceptsWallet(travel, initialWallet) ? travel.id : ""

  const convert = useConvert()
  const [converted, setConverted] = useState<{ original: string; amount: string; walletId: string } | null>(null)
  const [walletPicked, setWalletPicked] = useState(!!draft?.walletId)

  const { control, register, handleSubmit, setValue, getValues, formState } = useForm<TransactionForm>({
    resolver: zodResolver(transactionSchema),
    defaultValues: {
      tab: existing ? tabOf(existing.transactionType) : (draft?.tab ?? "expense"),
      amount: String(existing?.amount ?? draft?.amount ?? ""),
      categoryId: existing?.categoryId ?? draft?.categoryId ?? "",
      walletId: initialWallet?.id ?? "",
      date: dayKey(openedAt),
      note: existing?.note ?? draft?.note ?? "",
      counterparty: existing?.counterparty ?? draft?.counterparty ?? "",
      dueDate: existing?.dueDate?.slice(0, 10) ?? "",
      excludeFromReport: existing?.excludeFromReport ?? draft?.excludeFromReport ?? false,
      eventId: existing?.eventId ?? draft?.eventId ?? travelId,
    },
  })
  const { errors, isDirty } = formState
  const [tab, walletId, date, categoryId, eventId, note, amount, person] = useWatch({ control, name: ["tab", "walletId", "date", "categoryId", "eventId", "note", "amount", "counterparty"] })
  const wallet = wallets.find((w) => w.id === walletId)

  const { data: events } = useEvents()
  const eventsIn = (inWallet?: Wallet) =>
    inWallet
      ? (events ?? []).filter(
          (event) => event.id === (existing?.eventId ?? draft?.eventId) || (!isFinished(event) && acceptsWallet(event, inWallet)),
        )
      : []
  const eventOptions = eventsIn(wallet)
  // Sự kiện riêng của chủ ví: mình không thấy nên ô Sự kiện trống, lưu lại đừng làm mất.
  const hiddenEvent = !!existing?.eventId && !events?.some((event) => event.id === existing.eventId)

  const fits = (category: Category, inTab: Tab, inWallet?: Wallet) =>
    // Ví của ai thì dùng danh mục riêng của người đó: chủ ví không có danh mục riêng của mình.
    tabOf(category.transactionType) === inTab && (category.isSystem || category.customerId === inWallet?.customerId) &&
    // Danh mục đã tắt ở ví này; giao dịch cũ thì vẫn giữ được danh mục của nó.
    (category.id === existing?.categoryId || !inWallet?.hiddenCategoryIds.includes(category.id))

  const toOptions = useCategoryOptions()
  const choices = useMemo(
    () => categories.filter((c) => fits(c, tab, wallet) && (c.isActive || c.id === existing?.categoryId)),
    [categories, tab, wallet, existing?.categoryId],
  )
  const options = useMemo(() => toOptions(choices), [toOptions, choices])

  // Mở từ hoá đơn, sổ nợ hay sao chép thì các ô đã có sẵn nội dung.
  const quick = !existing && !draft?.title && !draft?.tab
  const fillFrom = (entry: QuickEntry, guessed?: Category) => {
    const options = { shouldDirty: true, shouldValidate: true }
    const own = usable.filter((w) => !isShared(w) && w.isActive)
    const { wallet: target, from } = wallet
      ? walletFor(entry.currencies, wallet, own, walletPicked, guessCurrency())
      : { wallet, from: undefined }
    const category = guessed && fits(guessed, tabOf(guessed.transactionType), target) ? guessed : undefined

    setConverted(null)
    if (target && target.id !== walletId) {
      setValue("walletId", target.id, options)
      dropUnfitEvent(target)
    }
    setValue("date", dayKey(entry.date), options)
    setValue("note", entry.note, options)
    setValue("counterparty", entry.person ?? "")
    if (category) setValue("tab", tabOf(category.transactionType))
    setValue("categoryId", category?.id ?? "", category && options)
    if (entry.amount <= 0) return
    if (!from || !target) return setValue("amount", String(entry.amount), options)

    // Để trống trong lúc chờ tỉ giá: lưu "40 €" thành 40 đ là sai hàng chục nghìn lần.
    setValue("amount", "")
    const original = formatMoney(entry.amount, from)
    // Trong lúc chờ mà người dùng đã tự nhập số hoặc đổi ví thì thôi.
    const untouched = () => getValues("walletId") === target.id && !getValues("amount")
    convert.mutate(
      { amount: entry.amount, from, to: target.currency },
      {
        onSuccess: (amount) => {
          if (!untouched()) return
          setValue("amount", amount, options)
          setConverted({ original, amount, walletId: target.id })
        },
        onError: (error) => {
          if (!untouched()) return
          if (getValues("note") === entry.note) setValue("note", [entry.note, original].filter(Boolean).join(" · "), options)
          toast.error(errorMessage(error))
        },
      },
    )
  }

  const fillFromReceipt = (receipt: Receipt, photo: Blob) => {
    const options = { shouldDirty: true, shouldValidate: true }
    const match = (item?: Wallet) => !receipt.currency || item?.currency === receipt.currency
    const nextWallet = match(wallet) ? wallet : usable.find(match)
    const { amount, currency, merchant } = receipt

    setPhotos((current) => [...current, { id: crypto.randomUUID(), blob: photo }])
    setValue("tab", "expense")
    setValue("counterparty", "")
    if (receipt.date) setValue("date", receipt.date, options)
    if (nextWallet) setValue("walletId", nextWallet.id, options)
    const category = categories.find((c) => c.id === receipt.categoryId)
    setValue("categoryId", category && fits(category, "expense", nextWallet ?? wallet) ? category.id : "", options)

    // Điền 12 đô vào ví VND là sai hàng chục nghìn lần mà nhìn qua không thấy, nên chỉ để ở ghi chú.
    const foreign = amount && !nextWallet
    setValue("amount", amount && nextWallet ? String(amount) : "", options)
    setValue("note", [merchant, foreign && `${amount} ${currency}`].filter(Boolean).join(" · "), options)
    if (foreign) toast.warning(t(`Hoá đơn tính bằng ${currency} nhưng bạn không có ví ${currency}. Hãy nhập số đã quy đổi.`, en`This receipt is in ${currency} but you don't have a ${currency} wallet. Please enter the converted amount.`))
    else if (!amount) toast.warning(t("Không đọc rõ số tiền trên hoá đơn. Bạn nhập giúp số tiền nhé.", "Couldn't read the amount on the receipt. Please enter it yourself."))
  }

  const dropUnfitCategory = (nextTab: Tab, nextWallet?: Wallet) => {
    const current = categories.find((c) => c.id === categoryId)
    if (current && !fits(current, nextTab, nextWallet)) setValue("categoryId", "")
  }

  const dropUnfitEvent = (next?: Wallet) => {
    if (eventId && events && !eventsIn(next).some((event) => event.id === eventId)) setValue("eventId", "", { shouldDirty: true })
  }

  const changeWallet = (next?: Wallet) => {
    setWalletPicked(true)
    dropUnfitCategory(tab, next)
    dropUnfitEvent(next)
  }

  const submit = handleSubmit((form) => {
    const category = categories.find((c) => c.id === form.categoryId)
    if (!category) return
    save.mutate(
      {
        id: existing?.id,
        newId,
        photos,
        bankTransactionId: draft?.bankTransactionId,
        input: {
          walletId: form.walletId,
          categoryId: category.id,
          // Tên giao dịch là tên danh mục, không phải ghi chú — giống app.
          description: category.name,
          amount: Number(form.amount),
          // Lấy từ danh mục, không lấy từ tab: tab Vay/Nợ gồm cả tiền vào lẫn tiền ra.
          transactionType: category.transactionType,
          transactionDate: withDay(form.date, openedAt).toISOString(),
          note: form.note.trim(),
          counterparty: form.tab === "debt" ? form.counterparty.trim() : "",
          dueDate: form.tab === "debt" && form.dueDate ? `${form.dueDate}T00:00:00Z` : existing && NO_DATE,
          excludeFromReport: form.excludeFromReport,
          eventId: form.eventId === (existing?.eventId ?? "") || (hiddenEvent && !form.eventId) ? undefined : form.eventId || NO_ID,
          billId: draft?.billId,
          billDueDate: draft?.billDueDate,
        },
      },
      {
        onSuccess: ({ failedPhotos }) => {
          if (failedPhotos > 0) toast.error(t(`Giao dịch đã lưu, nhưng ${failedPhotos} ảnh chưa gửi được. Mở lại giao dịch để thêm.`, en`The transaction was saved, but ${plural(failedPhotos, "photo")} couldn't be sent. Open the transaction again to add them.`))
          else toast.success(existing ? t("Đã lưu thay đổi.", "Changes saved.") : (draft?.done ?? t("Đã thêm giao dịch.", "Transaction added.")))
          onDone()
        },
      },
    )
  })

  if (usable.length === 0) {
    return <p className="p-6 text-sm text-muted">{t("Chưa có ví nào để ghi giao dịch. Hãy tạo ví ở trang Ví trước.", "You don't have a wallet yet. Please create one on the Wallets page first.")}</p>
  }

  return (
    <FormLayout
      onSubmit={submit}
      error={save.error}
      pending={save.isPending}
      disabled={!!existing && !isDirty}
      extra={
        existing && (
          <>
            <DeleteTransaction tx={existing} onDone={onDone} />
            <Button variant="outline" onClick={() => onCopy(draftFrom(existing))}>
              <Copy /> {t("Sao chép", "Copy")}
            </Button>
          </>
        )
      }
    >
        {quick && <ReceiptReader onRead={fillFromReceipt} />}
        {quick && (
          <QuickEntryLine
            currency={wallet?.currency ?? guessCurrency()}
            categories={categories.filter((c) => c.isActive && fits(c, tabOf(c.transactionType), wallet))}
            onRead={fillFrom}
          />
        )}
        <Segmented
          label={t("Loại giao dịch", "Transaction type")}
          options={TABS}
          value={tab}
          field={register("tab", { onChange: (event) => dropUnfitCategory(event.target.value, wallet) })}
        />

        <AmountField control={control} name="amount" label={t("Số tiền", "Amount")} currency={wallet?.currency ?? guessCurrency()} error={errors.amount?.message} autoFocus={!quick} large />
        {converted && converted.amount === amount && converted.walletId === walletId && (
          <p role="status" className="-mt-2 text-xs text-muted">{t(`Quy đổi từ ${converted.original} theo tỉ giá tham khảo.`, en`Converted from ${converted.original} at a reference rate.`)}</p>
        )}
        <CurrencyConverter currency={wallet?.currency ?? guessCurrency()} onConverted={(amount) => setValue("amount", amount, { shouldDirty: true, shouldValidate: true })} />

        <Field label={t("Danh mục", "Category")} error={errors.categoryId?.message}>
          {(props) => (
            // Gắn `value` để ô chọn theo kịp khi loại giao dịch và danh mục đổi cùng lúc.
            <Select {...props} {...register("categoryId")} value={categoryId}>
              <option value="">{t("Chọn danh mục", "Choose a category")}</option>
              {options.map((option) => (
                <option key={option.id} value={option.id}>
                  {option.label}
                </option>
              ))}
            </Select>
          )}
        </Field>

        {tab === "debt" && (
          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <Field label={t("Người vay hoặc cho vay", "Borrower or lender")} error={errors.counterparty?.message}>
                {(props) => <Input {...props} {...register("counterparty")} />}
              </Field>
              <PersonHint person={person} onPick={(name) => setValue("counterparty", name, { shouldDirty: true, shouldValidate: true })} />
            </div>
            <Field label={t("Hạn trả (có thể bỏ trống)", "Due date (optional)")}>{(props) => <Input type="date" {...props} {...register("dueDate")} />}</Field>
          </div>
        )}

        <div className="grid gap-4 sm:grid-cols-2">
          <Field label={t("Ví", "Wallet")} error={errors.walletId?.message}>
            {(props) => (
              <Select
                {...props}
                {...register("walletId", {
                  onChange: (event) => changeWallet(wallets.find((w) => w.id === event.target.value)),
                })}
              >
                {usable.map((item) => (
                  <option key={item.id} value={item.id}>
                    {item.name}
                    {item.currency !== "VND" && ` (${item.currency})`}
                  </option>
                ))}
              </Select>
            )}
          </Field>
          <Field label={t("Ngày", "Date")} error={errors.date?.message}>
            {(props) => <Input type="date" {...props} {...register("date")} />}
          </Field>
        </div>
        {date > dayKey(new Date()) && (
          <p className="text-xs text-warning">{t("Ngày này chưa tới, nên khoản này chưa tính vào số dư và ngân sách.", "This date is in the future, so it isn't counted in your balance or budgets yet.")}</p>
        )}

        {eventOptions.length > 0 && (
          <Field label={t("Sự kiện", "Event")}>
            {(props) => (
              <Select {...props} {...register("eventId")}>
                <option value="">{t("Không thuộc sự kiện nào", "No event")}</option>
                {eventOptions.map((event) => (
                  <option key={event.id} value={event.id}>
                    {event.name}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
        {!existing && !!travelId && eventId === travelId && (
          <p className="text-xs text-muted">{t(`Chế độ du lịch đang bật nên khoản này tự vào sự kiện “${travel?.name}”.`, en`Travel mode is on, so this goes into the event “${travel?.name}”.`)}</p>
        )}

        <Field label={t("Ghi chú", "Note")}>{(props) => <Input {...props} {...register("note")} />}</Field>
        {!categoryId && (
          <CategoryHint note={note} categories={choices} onPick={(category) => setValue("categoryId", category.id, { shouldDirty: true, shouldValidate: true })} />
        )}
        <Toggle
          label={t("Không tính vào báo cáo", "Leave out of reports")}
          hint={t("Vẫn trừ hoặc cộng vào số dư ví, nhưng không vào thu chi, ngân sách và báo cáo.", "It still changes the wallet balance, but isn't counted in income, spending, budgets or reports.")}
          {...register("excludeFromReport")}
        />
        {existing ? <TransactionPhotos tx={existing} editable /> : <NewPhotos photos={photos} onChange={setPhotos} />}
    </FormLayout>
  )
}
