"use client"

import { Plus } from "lucide-react"
import { useState } from "react"
import { toast } from "sonner"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView, Section } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, LOCALE, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { cn } from "@/shared/utils/cn"
import { ReminderDialog } from "./ReminderDialog"
import { useReminders, useUpdateReminder, type Reminder } from "./reminders.api"

const timeFormat = new Intl.DateTimeFormat(LOCALE, { dateStyle: "short", timeStyle: "short" })

function Row({ reminder, onEdit }: { reminder: Reminder; onEdit: () => void }) {
  const update = useUpdateReminder()
  const toggle = () =>
    update.mutate({ id: reminder.id, input: { isSent: !reminder.isSent } }, { onError: (error) => toast.error(errorMessage(error)) })

  return (
    <li className="flex items-center gap-3 rounded-xl px-3 hover:bg-subtle">
      <input
        type="checkbox"
        aria-label={t(`Đã xong: ${reminder.title}`, en`Done: ${reminder.title}`)}
        checked={reminder.isSent}
        disabled={update.isPending}
        onChange={toggle}
        className="size-5 shrink-0 accent-primary"
      />
      <button type="button" onClick={onEdit} className="min-w-0 flex-1 py-2.5 text-start">
        <span className={cn("block text-sm font-medium wrap-anywhere", reminder.isSent && "text-muted line-through")}>{reminder.title}</span>
        <span className={cn("block text-xs", reminder.isOverdue ? "text-expense" : "text-muted")}>
          {[timeFormat.format(new Date(reminder.remindAt)), reminder.isOverdue && t("quá hạn", "overdue"), reminder.reminderTypeName, reminder.relatedName]
            .filter(Boolean)
            .join(" • ")}
        </span>
        {reminder.message && <span className="block text-xs text-muted wrap-anywhere">{reminder.message}</span>}
      </button>
    </li>
  )
}

export function RemindersPage() {
  const query = useReminders()
  const [editing, setEditing] = useState<{ reminder?: Reminder } | null>(null)

  return (
    <>
      <PageHeader title={t("Nhắc nhở", "Reminders")}>
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> {t("Thêm nhắc nhở", "Add reminder")}
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {(reminders) =>
          reminders.length === 0 ? (
            <Card>
              <Empty>{t("Chưa có nhắc nhở nào. Ghi lại những việc đến hạn như đóng tiền nhà, trả nợ, xem lại ngân sách để không bỏ lỡ.", "No reminders yet. Note things that are due, like paying rent, repaying a debt or reviewing budgets, so you don't miss them.")}</Empty>
            </Card>
          ) : (
            <div className="flex flex-col gap-6">
              {[
                { title: t("Cần làm", "To do"), items: reminders.filter((reminder) => !reminder.isSent) },
                { title: t("Đã xong", "Done"), items: reminders.filter((reminder) => reminder.isSent) },
              ]
                .filter((group) => group.items.length > 0)
                .map((group) => (
                  <Section key={group.title} title={`${group.title} (${group.items.length})`}>
                    <Card className="p-2">
                      <ul>
                        {group.items.map((reminder) => (
                          <Row key={reminder.id} reminder={reminder} onEdit={() => setEditing({ reminder })} />
                        ))}
                      </ul>
                    </Card>
                  </Section>
                ))}
            </div>
          )
        }
      </QueryView>
      {editing && <ReminderDialog existing={editing.reminder} onClose={() => setEditing(null)} />}
    </>
  )
}
