"use client"

import { Eye, Pencil, UserMinus } from "lucide-react"
import { useState } from "react"
import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Empty, QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Dialog } from "@/shared/ui/dialog"
import { Field, Input, Select } from "@/shared/ui/field"
import { OptionMenu } from "@/shared/ui/menu"
import { permissionLabel, PERMISSIONS, useChangePermission, useDeleteShare, useInvite, useWalletShares, type WalletShare } from "./sharing.api"

function InviteForm({ walletId }: { walletId: string }) {
  const invite = useInvite(walletId)
  const [email, setEmail] = useState("")
  const [permission, setPermission] = useState(1)

  return (
    <form
      noValidate
      className="flex flex-col gap-3"
      onSubmit={(event) => {
        event.preventDefault()
        invite.mutate(
          { email: email.trim(), permission },
          {
            onSuccess: () => {
              toast.success(t("Đã gửi lời mời.", "Invitation sent."))
              setEmail("")
            },
          },
        )
      }}
    >
      <Field label={t("Email người muốn chia sẻ", "Email of the person to share with")} error={invite.error ? errorMessage(invite.error) : undefined}>
        {(props) => <Input {...props} type="email" autoComplete="off" value={email} onChange={(event) => setEmail(event.target.value)} />}
      </Field>
      <Field label={t("Quyền", "Permission")}>
        {(props) => (
          <Select {...props} value={permission} onChange={(event) => setPermission(Number(event.target.value))}>
            {PERMISSIONS.map((item) => (
              <option key={item.value} value={item.value}>
                {item.label}
              </option>
            ))}
          </Select>
        )}
      </Field>
      <p className="text-xs text-muted">{t(`${PERMISSIONS.find((item) => item.value === permission)?.hint} Người đó nhận được email, và thấy lời mời khi đăng nhập bằng đúng email này.`, en`${PERMISSIONS.find((item) => item.value === permission)?.hint} They get an email, and see the invitation when they log in with this same email.`)}</p>
      <Button type="submit" disabled={invite.isPending || !email.trim()}>
        {invite.isPending ? t("Đang gửi…", "Sending…") : t("Gửi lời mời", "Send invitation")}
      </Button>
    </form>
  )
}

export function ShareDialog({ wallet, onClose }: { wallet: { id: string; name: string }; onClose: () => void }) {
  const query = useWalletShares(wallet.id)
  const change = useChangePermission()
  const remove = useDeleteShare()
  const [removing, setRemoving] = useState<WalletShare | null>(null)

  if (removing) {
    return (
      <ConfirmDialog
        title={removing.isAccepted ? t("Gỡ khỏi ví?", "Remove from wallet?") : t("Huỷ lời mời?", "Cancel invitation?")}
        message={
          removing.isAccepted
            ? t(`${removing.name ?? removing.email} sẽ không còn thấy ví này. Những giao dịch người đó đã ghi vẫn được giữ lại.`, en`${removing.name ?? removing.email} will no longer see this wallet. Transactions they recorded are kept.`)
            : t(`Lời mời gửi tới ${removing.email} sẽ không còn hiệu lực.`, en`The invitation sent to ${removing.email} will no longer work.`)
        }
        action={removing.isAccepted ? t("Gỡ", "Remove") : t("Huỷ lời mời", "Cancel invitation")}
        danger
        pending={remove.isPending}
        error={remove.error}
        onConfirm={() => remove.mutate(removing.id, { onSuccess: () => setRemoving(null) })}
        onClose={() => setRemoving(null)}
      />
    )
  }

  return (
    <Dialog open onClose={onClose} title={t(`Chia sẻ ví ${wallet.name}`, en`Share ${wallet.name}`)}>
      <div className="flex flex-col gap-5 overflow-y-auto p-5">
        <InviteForm walletId={wallet.id} />
        <div className="border-t pt-4">
          <QueryView query={query} rows={2}>
            {(shares) =>
              shares.length === 0 ? (
                <Empty>{t("Chưa chia sẻ ví này với ai.", "This wallet isn't shared with anyone yet.")}</Empty>
              ) : (
                <ul className="flex flex-col gap-2">
                  {shares.map((share) => (
                    <li key={share.id} className="flex items-center gap-2">
                      <span className="min-w-0 flex-1">
                        <span className="block truncate text-sm font-medium">{share.name ?? share.email}</span>
                        <span className="block text-xs text-muted">
                          {[share.name && share.email, permissionLabel(share.permission), !share.isAccepted && t("đang chờ đồng ý", "waiting to accept")].filter(Boolean).join(" • ")}
                        </span>
                      </span>
                      <OptionMenu
                        label={t(`Tuỳ chọn cho ${share.name ?? share.email}`, en`Options for ${share.name ?? share.email}`)}
                        options={[
                          {
                            label: share.permission === 1 ? t("Đổi thành được ghi giao dịch", "Allow recording transactions") : t("Đổi thành chỉ xem", "Change to view only"),
                            icon: share.permission === 1 ? <Pencil /> : <Eye />,
                            onSelect: () =>
                              change.mutate(
                                { id: share.id, permission: share.permission === 1 ? 2 : 1 },
                                { onError: (error) => toast.error(errorMessage(error)) },
                              ),
                          },
                          {
                            label: share.isAccepted ? t("Gỡ khỏi ví", "Remove from wallet") : t("Huỷ lời mời", "Cancel invitation"),
                            icon: <UserMinus />,
                            danger: true,
                            onSelect: () => setRemoving(share),
                          },
                        ]}
                      />
                    </li>
                  ))}
                </ul>
              )
            }
          </QueryView>
        </div>
        <p className="text-xs text-muted">
          {t("Người được mời phải bấm Đồng ý mới thấy ví. Họ xem được toàn bộ giao dịch và tên các danh mục bạn tự tạo. Chỉ bạn mới sửa, xoá ví và mời thêm người.", "The person you invite must accept before they see the wallet. They can see all its transactions and the names of categories you created. Only you can edit or delete the wallet and invite others.")}{" "}
          {t("Ai dùng chung ví cũng thấy các sự kiện gắn với ví đó.", "People who share a wallet also see the events set to that wallet.")}
        </p>
      </div>
    </Dialog>
  )
}
