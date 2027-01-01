"use client"

import { errorMessage } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Dialog } from "@/shared/ui/dialog"

/** `message` phải nói rõ chuyện gì sẽ mất và chuyện gì vẫn còn. */
export function ConfirmDialog({
  title,
  message,
  action,
  danger,
  pending,
  error,
  onConfirm,
  onClose,
}: {
  title: string
  message: string
  action: string
  danger?: boolean
  pending: boolean
  error: unknown
  onConfirm: () => void
  onClose: () => void
}) {
  return (
    <Dialog open onClose={onClose} title={title} className="sm:max-w-sm">
      <div className="flex flex-col gap-3 p-5 text-sm">
        <p>{message}</p>
        {!!error && (
          <p role="alert" className="text-expense">
            {errorMessage(error)}
          </p>
        )}
      </div>
      <footer className="flex justify-end gap-2 border-t p-4">
        <Button variant="outline" onClick={onClose}>
          {t("Huỷ", "Cancel")}
        </Button>
        <Button variant={danger ? "danger" : "primary"} disabled={pending} onClick={onConfirm}>
          {action}
        </Button>
      </footer>
    </Dialog>
  )
}
