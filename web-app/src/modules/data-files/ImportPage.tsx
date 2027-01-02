"use client"

import { CircleCheck, Undo2 } from "lucide-react"
import { useMemo, useRef, useState, type ReactNode } from "react"
import { AppIcon, useCategories, useCategoryGroups, type Category } from "@/modules/categories"
import { isShared, useWallets, type Wallet } from "@/modules/wallets"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, LoadError, Skeleton } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, language, LOCALE, plural, t } from "@/shared/lib/i18n"
import { usePlanLimits } from "@/shared/lib/planLimits"
import { useSessionUser } from "@/shared/lib/session"
import { Button } from "@/shared/ui/button"
import { BackToSettings } from "./BackToSettings"
import { FileError } from "./cell"
import { useAllTransactions, useImport, useUndoImport } from "./files.api"
import { personKey, similarPeople } from "./importPeople"
import { buildPlan } from "./importPlan"
import { ImportPreview } from "./ImportPreview"
import { parseRows } from "./importRows"
import { detectTable, isReady, withColumn, type ImportTable } from "./importTable"
import { readTable } from "./readTable"

interface Loaded {
  name: string
  table: ImportTable
  openedAt: Date
}

const Message = ({ icon, title, children }: { icon: ReactNode; title: string; children?: ReactNode }) => (
  <Card className="mx-auto flex max-w-xl flex-col items-center gap-4 py-10 text-center">
    {icon}
    <h2 className="text-lg font-bold">{title}</h2>
    {children}
  </Card>
)

const Alert = ({ children }: { children: ReactNode }) => (
  <p role="alert" className="rounded-xl bg-expense/10 px-3.5 py-2.5 text-sm text-expense">
    {children}
  </p>
)

export function ImportPage() {
  const user = useSessionUser()
  const walletQuery = useWallets()
  const categoryQuery = useCategories()
  const historyQuery = useAllTransactions()
  const groupQuery = useCategoryGroups()
  const { data: limits } = usePlanLimits()
  const importing = useImport()
  const undoing = useUndoImport()

  const input = useRef<HTMLInputElement>(null)
  const ids = useRef(new Map<string, string>())
  const [loaded, setLoaded] = useState<Loaded | null>(null)
  const [fileError, setFileError] = useState<string | null>(null)
  const [walletChoices, setWalletChoices] = useState<Record<string, Wallet>>({})
  const [categoryChoices, setCategoryChoices] = useState<Record<string, Category | null>>({})
  /** Khoá của những tên người dùng xác nhận là cùng một người. */
  const [samePeople, setSamePeople] = useState<string[]>([])
  /** Null = chưa đụng tới, theo gợi ý. */
  const [keepChoice, setKeepChoice] = useState<boolean | null>(null)
  const [done, setDone] = useState<{ ids: string[]; count: number } | null>(null)

  const wallets = useMemo(() => walletQuery.data?.filter((wallet) => !isShared(wallet)), [walletQuery.data])
  const categories = useMemo(
    () => categoryQuery.data?.filter((category) => category.isSystem || category.customerId === user?.id),
    [categoryQuery.data, user?.id],
  )
  const history = historyQuery.data

  const plan = useMemo(() => {
    // Nhập xong thì sổ tải lại; tính lại lúc đó là mọi dòng đều thành "đã có".
    if (!loaded || done || !isReady(loaded.table) || !wallets?.length || !categories || !history) return null
    return buildPlan({ ...parseRows(loaded.table, loaded.openedAt), wallets, categories, history, now: loaded.openedAt, walletChoices, categoryChoices })
  }, [loaded, done, wallets, categories, history, walletChoices, categoryChoices])

  const people = useMemo(
    () => (plan && history && wallets ? similarPeople(plan.transactions, history, new Set(wallets.map((wallet) => wallet.id)), language) : []),
    [plan, history, wallets],
  )
  const personOf = (name: string) => people.find(({ key }) => key === personKey(name) && samePeople.includes(key))?.target ?? name

  const resetChoices = () => {
    setSamePeople([])
    setWalletChoices({})
    setCategoryChoices({})
  }

  const open = async (file?: File) => {
    if (!file) return
    setFileError(null)
    importing.reset()
    try {
      const table = detectTable(await readTable(new Uint8Array(await file.arrayBuffer())))
      ids.current.clear()
      resetChoices()
      setKeepChoice(null)
      setLoaded({ name: file.name, table, openedAt: new Date() })
    } catch (error) {
      setFileError(error instanceof FileError ? error.message : t("Không mở được file này. Hãy thử lại.", "Couldn't open this file. Please try again."))
    }
  }

  const restart = () => {
    setDone(null)
    setLoaded(null)
    importing.reset()
    undoing.reset()
  }

  const picker = (
    <input
      ref={input}
      type="file"
      aria-label={t("Chọn file giao dịch", "Choose a transactions file")}
      accept=".xlsx,.csv,.txt,.tsv"
      className="hidden"
      onChange={(event) => {
        void open(event.target.files?.[0])
        // Chọn lại đúng file vừa sửa thì trình duyệt cũng phải báo.
        event.target.value = ""
      }}
    />
  )

  const loadError = walletQuery.error ?? categoryQuery.error ?? historyQuery.error ?? groupQuery.error
  const ready = wallets && categories && history && groupQuery.data

  const body = () => {
    if (!ready) {
      if (!loadError) return <Skeleton />
      const retry = () => [walletQuery, categoryQuery, historyQuery, groupQuery].forEach((query) => void query.refetch())
      return (
        <Card>
          <LoadError error={loadError} onRetry={retry} />
        </Card>
      )
    }

    if (done) {
      const undone = undoing.isSuccess
      return (
        <Message
          icon={undone ? <Undo2 aria-hidden className="size-12 text-primary" /> : <CircleCheck aria-hidden className="size-12 text-primary" />}
          title={undone ? t("Đã hoàn tác. Danh mục mới tạo vẫn được giữ lại.", "Import undone. New categories were kept.") : t(`Đã nhập ${done.count.toLocaleString(LOCALE)} giao dịch`, en`Imported ${plural(done.count, "transaction")}`)}
        >
          {undoing.error && <Alert>{errorMessage(undoing.error)}</Alert>}
          <div className="flex flex-wrap justify-center gap-3">
            {!undone && (
              <Button variant="outline" disabled={undoing.isPending} onClick={() => undoing.mutate(done.ids)}>
                <Undo2 /> {t("Hoàn tác", "Undo")}
              </Button>
            )}
            <Button onClick={restart}>{t("Nhập file khác", "Import another file")}</Button>
          </div>
        </Message>
      )
    }

    if (!loaded) {
      return (
        <Message icon={<AppIcon name="importFile" className="size-18" />} title={t("Chuyển giao dịch từ app khác hoặc bảng tính vào đây", "Bring transactions in from another app or a spreadsheet")}>
          <p className="max-w-md text-sm text-muted">
            {t("File .xlsx hoặc .csv, cần có cột ngày và cột số tiền. Nếu có thêm cột danh mục, ví, ghi chú thì cũng nhận. Bạn xem trước toàn bộ rồi mới nhập, và có thể hoàn tác ngay sau đó.", "An .xlsx or .csv file with a date column and an amount column. Category, wallet and note columns are used too if present. You review everything before importing, and can undo right after.")}
          </p>
          {wallets.length === 0 ? (
            <Alert>{t("Bạn cần tạo ít nhất một ví trước khi nhập.", "You need at least one wallet before importing.")}</Alert>
          ) : (
            <Button className="h-11" onClick={() => input.current?.click()}>
              {t("Chọn file", "Choose file")}
            </Button>
          )}
          {fileError && <Alert>{fileError}</Alert>}
        </Message>
      )
    }

    // Ví đang có tiền thì số dư đó thường là số thật hôm nay; cộng thêm cả lịch sử cũ vào là sai.
    const keepBalance = keepChoice ?? wallets.some((wallet) => plan?.balanceChanges.has(wallet.id) && wallet.balance !== 0)
    const blocked = limits?.canCreateExpenseCategory === false ? (plan?.categoryGroups.filter((group) => !group.category && group.isOutgoing) ?? []) : []

    const run = () => {
      if (!plan) return
      const idOf = (key: string) => {
        const id = ids.current.get(key) ?? crypto.randomUUID()
        ids.current.set(key, id)
        return id
      }
      importing.mutate(
        { plan, keepBalance, groups: groupQuery.data, idOf, personOf },
        { onSuccess: (created) => setDone({ ids: created, count: plan.transactions.length }) },
      )
    }

    return (
      <ImportPreview
        fileName={loaded.name}
        table={loaded.table}
        plan={plan}
        wallets={wallets}
        categories={categories}
        people={people}
        samePeople={samePeople}
        personOf={personOf}
        keepBalance={keepBalance}
        pending={importing.isPending}
        blocked={blocked.length > 0}
        alerts={
          <>
            {fileError && <Alert>{fileError}</Alert>}
            {importing.error && <Alert>{errorMessage(importing.error)}</Alert>}
            {blocked.length > 0 && (
              <Alert>{t(`Gói miễn phí không tạo thêm được danh mục chi tiêu (${blocked.map((group) => group.newName).join(", ")}). Hãy chọn danh mục có sẵn cho các nhóm này.`, en`You can't create more expense categories on the free plan (${blocked.map((group) => group.newName).join(", ")}). Please choose existing categories for these groups.`)}</Alert>
            )}
          </>
        }
        onOtherFile={() => input.current?.click()}
        onColumn={(field, column) => {
          setLoaded({ ...loaded, table: withColumn(loaded.table, field, column) })
          resetChoices()
        }}
        onWallet={(name, wallet) => setWalletChoices({ ...walletChoices, [name]: wallet })}
        onCategory={(key, category) => {
          setCategoryChoices({ ...categoryChoices, [key]: category })
        }}
        onSamePerson={(key, same) => setSamePeople(same ? [...samePeople, key] : samePeople.filter((item) => item !== key))}
        onKeepBalance={setKeepChoice}
        onImport={run}
      />
    )
  }

  return (
    <>
      <BackToSettings />
      <PageHeader title={t("Nhập từ file", "Import from a file")} />
      {picker}
      {body()}
    </>
  )
}
