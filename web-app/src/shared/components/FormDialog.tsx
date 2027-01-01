"use client"

import { Pencil, Trash2 } from "lucide-react"
import { useRef, useState, type ComponentProps, type ReactNode } from "react"
import { toast } from "sonner"
import { errorMessage } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Dialog } from "@/shared/ui/dialog"

/**
 * Hộp thoại có form: đang nhập dở mà đóng thì hỏi lại.
 *
 * Chỉ dựng khi cần mở (`{editing && <FormDialog …>}`), để mỗi lần mở là một form mới tinh.
 */
export function FormDialog({ title, onClose, children }: { title: string; onClose: () => void; children: ReactNode }) {
  const dirty = useRef(false)
  const [askDiscard, setAskDiscard] = useState(false)
  const markDirty = () => {
    dirty.current = true
  }

  return (
    <Dialog open onClose={() => (dirty.current ? setAskDiscard(true) : onClose())} title={title}>
      {askDiscard && (
        <div role="alert" className="flex flex-wrap items-center gap-2 border-b bg-subtle px-5 py-3 text-sm">
          <span className="flex-1">{t("Bỏ những gì đang nhập?", "Discard what you're entering?")}</span>
          <Button variant="outline" onClick={() => setAskDiscard(false)}>
            {t("Nhập tiếp", "Keep editing")}
          </Button>
          <Button variant="danger" onClick={onClose}>
            {t("Bỏ", "Discard")}
          </Button>
        </div>
      )}
      {/* onChange và onPaste nổi lên từ mọi ô bên trong, khỏi phải nghe từng ô. */}
      <div className="flex min-h-0 flex-col" onChange={markDirty} onPaste={markDirty}>
        {children}
      </div>
    </Dialog>
  )
}

export function FormLayout({
  onSubmit,
  error,
  pending,
  disabled,
  submitLabel = t("Lưu", "Save"),
  extra,
  children,
}: {
  onSubmit: ComponentProps<"form">["onSubmit"]
  error: unknown
  pending: boolean
  disabled?: boolean
  submitLabel?: string
  /** Nút bên trái chân form, thường là nút Xoá. */
  extra?: ReactNode
  children: ReactNode
}) {
  return (
    <form onSubmit={onSubmit} noValidate className="flex min-h-0 flex-col">
      <div className="flex flex-col gap-4 overflow-y-auto p-5">
        {children}
        {!!error && (
          <p role="alert" className="rounded-xl bg-expense/10 px-3.5 py-2.5 text-sm text-expense">
            {errorMessage(error)}
          </p>
        )}
      </div>
      <footer className="flex items-center gap-3 border-t p-4">
        {extra}
        <Button type="submit" className="ml-auto min-w-28" disabled={pending || disabled}>
          {pending ? t("Đang lưu…", "Saving…") : submitLabel}
        </Button>
      </footer>
    </form>
  )
}

/** Hỏi lại ngay tại chỗ nút Xoá. `question` phải nói rõ chuyện gì sẽ mất hoặc đổi theo. */
export function DeleteButton({
  question,
  done,
  remove,
  onDone,
}: {
  question: string
  done: string
  remove: { isPending: boolean; mutate: (input: void, options: { onSuccess: () => void; onError: (error: Error) => void }) => void }
  onDone: () => void
}) {
  const [asking, setAsking] = useState(false)

  if (!asking) {
    return (
      <Button variant="danger" onClick={() => setAsking(true)}>
        <Trash2 />{t(" Xoá", " Delete")}
      </Button>
    )
  }

  return (
    <div role="alert" className="flex flex-1 flex-wrap items-center gap-2 text-sm">
      <span className="min-w-40 flex-1">{question}</span>
      <Button variant="outline" onClick={() => setAsking(false)}>
        {t("Giữ lại", "Keep")}
      </Button>
      <Button
        variant="danger"
        disabled={remove.isPending}
        onClick={() =>
          remove.mutate(undefined, {
            onSuccess: () => {
              toast.success(done)
              onDone()
            },
            onError: (error) => toast.error(errorMessage(error)),
          })
        }
      >
        {t("Xoá", "Delete")}
      </Button>
    </div>
  )
}

/** Báo thứ đang chặn việc lưu, hiện ngay từ lúc mở form. */
export const FormNotice = ({ children }: { children: ReactNode }) => (
  <p role="status" className="rounded-xl bg-warning/10 px-3.5 py-2.5 text-sm">
    {children}
  </p>
)

export const EditButton = ({ label, onClick }: { label: string; onClick: () => void }) => (
  <button type="button" aria-label={label} title={label} onClick={onClick} className="shrink-0 rounded-lg p-2 text-muted hover:bg-subtle">
    <Pencil className="size-4" />
  </button>
)

export const Toggle = ({ label, hint, ...props }: ComponentProps<"input"> & { label: string; hint?: string }) => (
  <label className="flex cursor-pointer items-center gap-3 text-sm">
    <span className="flex-1">
      {label}
      {hint && <span className="block text-xs text-muted">{hint}</span>}
    </span>
    <input type="checkbox" className="size-5 shrink-0 accent-primary" {...props} />
  </label>
)
