"use client"

import { Eye, Pencil, UserMinus } from "lucide-react"
import { useState } from "react"
import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Empty, QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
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
              toast.success("Đã gửi lời mời.")
              setEmail("")
            },
          },
        )
      }}
    >
      <Field label="Email người muốn chia sẻ" error={invite.error ? errorMessage(invite.error) : undefined}>
        {(props) => <Input {...props} type="email" autoComplete="off" value={email} onChange={(event) => setEmail(event.target.value)} />}
      </Field>
      <Field label="Quyền">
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
      <p className="text-xs text-muted">
        {PERMISSIONS.find((item) => item.value === permission)?.hint} Người đó nhận được email, và thấy lời mời khi đăng nhập bằng đúng
        email này.
      </p>
      <Button type="submit" disabled={invite.isPending || !email.trim()}>
        {invite.isPending ? "Đang gửi…" : "Gửi lời mời"}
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
        title={removing.isAccepted ? "Gỡ khỏi ví?" : "Huỷ lời mời?"}
        message={
          removing.isAccepted
            ? `${removing.name ?? removing.email} sẽ không còn thấy ví này. Những giao dịch người đó đã ghi vẫn được giữ lại.`
            : `Lời mời gửi tới ${removing.email} sẽ không còn hiệu lực.`
        }
        action={removing.isAccepted ? "Gỡ" : "Huỷ lời mời"}
        danger
        pending={remove.isPending}
        error={remove.error}
        onConfirm={() => remove.mutate(removing.id, { onSuccess: () => setRemoving(null) })}
        onClose={() => setRemoving(null)}
      />
    )
  }

  return (
    <Dialog open onClose={onClose} title={`Chia sẻ ví ${wallet.name}`}>
      <div className="flex flex-col gap-5 overflow-y-auto p-5">
        <InviteForm walletId={wallet.id} />
        <div className="border-t pt-4">
          <QueryView query={query} rows={2}>
            {(shares) =>
              shares.length === 0 ? (
                <Empty>Chưa chia sẻ ví này với ai.</Empty>
              ) : (
                <ul className="flex flex-col gap-2">
                  {shares.map((share) => (
                    <li key={share.id} className="flex items-center gap-2">
                      <span className="min-w-0 flex-1">
                        <span className="block truncate text-sm font-medium">{share.name ?? share.email}</span>
                        <span className="block text-xs text-muted">
                          {[share.name && share.email, permissionLabel(share.permission), !share.isAccepted && "đang chờ đồng ý"].filter(Boolean).join(" • ")}
                        </span>
                      </span>
                      <OptionMenu
                        label={`Tuỳ chọn cho ${share.name ?? share.email}`}
                        options={[
                          {
                            label: share.permission === 1 ? "Đổi thành được ghi giao dịch" : "Đổi thành chỉ xem",
                            icon: share.permission === 1 ? <Pencil /> : <Eye />,
                            onSelect: () =>
                              change.mutate(
                                { id: share.id, permission: share.permission === 1 ? 2 : 1 },
                                { onError: (error) => toast.error(errorMessage(error)) },
                              ),
                          },
                          {
                            label: share.isAccepted ? "Gỡ khỏi ví" : "Huỷ lời mời",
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
          Người được mời phải bấm Đồng ý mới thấy ví. Họ xem được toàn bộ giao dịch và tên các danh mục bạn tự tạo. Chỉ bạn mới sửa, xoá
          ví và mời thêm người.
        </p>
      </div>
    </Dialog>
  )
}
