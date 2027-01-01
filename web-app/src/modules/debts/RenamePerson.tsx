"use client"

import { useRouter } from "next/navigation"
import { useState } from "react"
import { toast } from "sonner"
import { similarPerson } from "@/modules/transactions/similarPerson"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { en, language, t } from "@/shared/lib/i18n"
import { withQuery } from "@/shared/lib/query"
import { Button } from "@/shared/ui/button"
import { Field, Input } from "@/shared/ui/field"
import { keyOf, useDebtBook, useRenamePerson } from "./debts.api"

const mergeNote = (name: string, target: string) =>
  t(
    `Mọi khoản vay nợ của ${name} sẽ chuyển sang ${target}. Chỉ gộp khi đây là cùng một người, vì gộp rồi không tách lại được.`,
    en`All loans and repayments under ${name} will move to ${target}. Only merge if they are the same person, because this can't be undone.`,
  )

/** Nút đổi tên; gõ trùng tên người khác thì thành gộp. Có người tên gần giống thì mời gộp luôn. */
export function RenamePerson({ name, currency }: { name: string; currency: string }) {
  const router = useRouter()
  const { data } = useDebtBook()
  const rename = useRenamePerson()
  const [editing, setEditing] = useState(false)
  const [merging, setMerging] = useState<string | null>(null)
  const [typed, setTyped] = useState(name)

  const others = [...new Map((data?.debts ?? []).filter((debt) => keyOf(debt.name) !== keyOf(name)).map((debt) => [keyOf(debt.name), debt.name])).values()]
  const similar = similarPerson(name, others, language)
  const target = others.find((other) => keyOf(other) === keyOf(typed))

  const save = (newName: string) =>
    rename.mutate(
      { name, newName },
      {
        onSuccess: () => {
          setEditing(false)
          setMerging(null)
          toast.success(t("Đã lưu thay đổi.", "Changes saved."))
          router.replace(withQuery("/debts/person", { name: newName, currency }))
        },
      },
    )
  const open = (action: () => void) => {
    rename.reset()
    action()
  }

  return (
    <>
      {similar && (
        <Button variant="outline" onClick={() => open(() => setMerging(similar))}>
          {t(`Gộp với ${similar}`, en`Merge with ${similar}`)}
        </Button>
      )}
      <Button
        variant="outline"
        onClick={() =>
          open(() => {
            setTyped(name)
            setEditing(true)
          })
        }
      >
        {t("Đổi tên hoặc gộp", "Rename or merge")}
      </Button>

      {merging && (
        <ConfirmDialog
          title={t(`Gộp ${name} vào ${merging}?`, en`Merge ${name} into ${merging}?`)}
          message={mergeNote(name, merging)}
          action={t("Gộp", "Merge")}
          pending={rename.isPending}
          error={rename.error}
          onConfirm={() => save(merging)}
          onClose={() => setMerging(null)}
        />
      )}
      {editing && (
        <FormDialog title={t("Đổi tên hoặc gộp", "Rename or merge")} onClose={() => setEditing(false)}>
          <FormLayout
            onSubmit={(event) => {
              event.preventDefault()
              save(target ?? typed.trim())
            }}
            error={rename.error}
            pending={rename.isPending}
            disabled={!typed.trim() || typed.trim() === name}
            submitLabel={target ? t("Gộp", "Merge") : undefined}
          >
            <Field label={t("Người vay hoặc cho vay", "Borrower or lender")}>
              {(props) => <Input {...props} autoFocus maxLength={100} list="debt-people" value={typed} onChange={(event) => setTyped(event.target.value)} />}
            </Field>
            <datalist id="debt-people">
              {others.map((other) => (
                <option key={other} value={other} />
              ))}
            </datalist>
            <p role="status" className="text-sm text-muted">
              {target ? mergeNote(name, target) : t("Gõ tên một người đã có trong sổ nợ để gộp hai người làm một.", "Type the name of someone already in your debt book to merge the two.")}
            </p>
          </FormLayout>
        </FormDialog>
      )}
    </>
  )
}
