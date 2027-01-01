"use client"

import { Check, Copy, Landmark } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { toast } from "sonner"
import { API_BASE_URL } from "@/configs/constants"
import { isShared, useWallets } from "@/modules/wallets"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Card, QueryView, Section } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, LOCALE, t } from "@/shared/lib/i18n"
import { usePlanLimits } from "@/shared/lib/planLimits"
import { Button } from "@/shared/ui/button"
import { Dialog } from "@/shared/ui/dialog"
import { Field, Select } from "@/shared/ui/field"
import { useBankLinks, useConnectBank, useDisconnectBank, type BankLink } from "./bank.api"

const dateFormat = new Intl.DateTimeFormat(LOCALE, { dateStyle: "short", timeStyle: "short" })

function CopyField({ label, value }: { label: string; value: string }) {
  const [copied, setCopied] = useState(false)
  return (
    <div className="flex items-center gap-3 rounded-xl bg-subtle p-3">
      <span className="min-w-0 flex-1">
        <span className="block text-xs text-muted">{label}</span>
        <span className="block text-sm break-all select-all">{value}</span>
      </span>
      <Button
        variant="outline"
        className="px-3"
        aria-label={t(`Sao chép ${label.toLowerCase()}`, en`Copy ${label.toLowerCase()}`)}
        onClick={() =>
          navigator.clipboard.writeText(value).then(
            () => setCopied(true),
            () => toast.error(t("Không sao chép được, hãy bôi đen rồi chép.", "Couldn't copy. Please select the text and copy it.")),
          )
        }
      >
        {copied ? <Check /> : <Copy />}
      </Button>
    </div>
  )
}

/** Khoá chỉ hiện một lần nên hộp thoại này chỉ đóng bằng nút. */
const Guide = ({ link, onClose }: { link: BankLink; onClose: () => void }) => (
  <Dialog open onClose={onClose} title={t(`Nối ví ${link.walletName} với SePay`, en`Connect ${link.walletName} to SePay`)}>
    <div className="flex flex-col gap-4 overflow-y-auto p-5 text-sm">
      <ol className="flex list-decimal flex-col gap-2 ps-5">
        <li>{t("Mở tài khoản ở sepay.vn rồi thêm tài khoản ngân hàng của bạn.", "Create an account at sepay.vn and add your bank account there.")}</li>
        <li>{t("Vào mục WebHooks, bấm Thêm webhook, chọn cả sự kiện có tiền vào và có tiền ra.", "Go to WebHooks, click Add webhook, and choose both money-in and money-out events.")}</li>
        <li>{t("Dán địa chỉ nhận bên dưới vào ô gọi tới URL.", "Paste the receiving address below into the call URL field.")}</li>
        <li>{t("Chọn kiểu chứng thực API Key rồi dán khoá bên dưới.", "Choose API Key authentication and paste the key below.")}</li>
      </ol>
      <CopyField label={t("Địa chỉ nhận", "Receiving address")} value={`${API_BASE_URL}/api/bank-links/sepay`} />
      <CopyField label={t("Khoá", "Key")} value={link.key ?? ""} />
      <p className="text-xs text-warning">
        {t("Khoá chỉ hiện một lần. Ai có khoá này gửi được giao dịch giả vào danh sách chờ của bạn, nên đừng chia sẻ.", "This key is shown only once. Anyone who has it can send fake transactions to your waiting list, so don't share it.")}
      </p>
    </div>
    <footer className="flex justify-end border-t p-4">
      <Button onClick={onClose}>{t("Đã dán xong", "I've pasted it")}</Button>
    </footer>
  </Dialog>
)

export function BankLinks() {
  const links = useBankLinks()
  const { data: wallets } = useWallets()
  const { data: plan } = usePlanLimits()
  const connect = useConnectBank()
  const disconnect = useDisconnectBank()
  const [walletId, setWalletId] = useState("")
  const [created, setCreated] = useState<BankLink | null>(null)
  const [asking, setAsking] = useState<{ link: BankLink; action: "renew" | "remove" } | null>(null)

  const free = (wallets ?? []).filter(
    (wallet) => wallet.isActive && !isShared(wallet) && wallet.currency === "VND" && !links.data?.some((link) => link.walletId === wallet.id),
  )
  const closeAsk = () => {
    connect.reset()
    disconnect.reset()
    setAsking(null)
  }

  return (
    <Section title={t("Liên kết ngân hàng", "Bank links")}>
      <Card className="flex flex-col gap-4 text-sm">
        <p className="text-muted">
          {t("SePay là dịch vụ theo dõi biến động số dư, bạn tự mở tài khoản và nối ngân hàng ở đó. Chúng tôi không hỏi và không biết mật khẩu ngân hàng của bạn.", "SePay is a service that tracks balance changes. You create an account and connect your bank there yourself. We never ask for or see your bank password.")}
        </p>
        <QueryView query={links} rows={1}>
          {(items) =>
            items.length > 0 && (
              <ul className="flex flex-col gap-3">
                {items.map((link) => (
                  <li key={link.walletId} className="flex flex-wrap items-center gap-3 border-t pt-3">
                    <Landmark aria-hidden className="size-5 shrink-0 text-primary" />
                    <span className="min-w-0 flex-1">
                      <span className="block truncate font-medium">{link.walletName}</span>
                      <span className="block text-xs text-muted">
                        {link.lastReceivedAt ? t(`Nhận gần nhất: ${dateFormat.format(new Date(link.lastReceivedAt))}`, en`Last received: ${dateFormat.format(new Date(link.lastReceivedAt))}`) : t("Chưa nhận được giao dịch nào", "No transactions received yet")}
                      </span>
                    </span>
                    <span className="flex gap-2">
                      {plan?.isPremium && (
                        <Button variant="outline" onClick={() => setAsking({ link, action: "renew" })}>
                          {t("Tạo khoá mới", "Create a new key")}
                        </Button>
                      )}
                      <Button variant="danger" onClick={() => setAsking({ link, action: "remove" })}>
                        {t("Huỷ", "Cancel")}
                      </Button>
                    </span>
                  </li>
                ))}
              </ul>
            )
          }
        </QueryView>
        {plan && !plan.isPremium ? (
          <p>
            {t("Liên kết ngân hàng cần gói Premium.", "Bank linking needs a Premium plan.")}{" "}
            <Link href="/premium" className="font-medium text-primary hover:underline">
              {t("Xem các gói", "See plans")}
            </Link>
          </p>
        ) : free.length === 0 ? (
          wallets && links.data && <p className="text-muted">{t("Không còn ví VND nào chưa liên kết.", "There are no unlinked VND wallets left.")}</p>
        ) : (
          <div className="flex flex-wrap items-end gap-2">
            <div className="min-w-48 flex-1">
              <Field label={t("Ví của tài khoản ngân hàng", "Wallet for this bank account")}>
                {(props) => (
                  <Select {...props} value={walletId} onChange={(event) => setWalletId(event.target.value)}>
                    <option value="">{t("Chọn ví", "Choose a wallet")}</option>
                    {free.map((wallet) => (
                      <option key={wallet.id} value={wallet.id}>
                        {wallet.name}
                      </option>
                    ))}
                  </Select>
                )}
              </Field>
            </div>
            <Button
              className="h-11"
              disabled={!walletId || connect.isPending}
              onClick={() =>
                connect.mutate(walletId, {
                  onSuccess: (link) => {
                    setWalletId("")
                    setCreated(link)
                  },
                  onError: (error) => toast.error(errorMessage(error)),
                })
              }
            >
              {t("Liên kết", "Link")}
            </Button>
          </div>
        )}
      </Card>
      {created && <Guide link={created} onClose={() => setCreated(null)} />}
      {asking && (
        <ConfirmDialog
          title={asking.action === "renew" ? t("Tạo khoá mới", "Create a new key") : t("Huỷ liên kết", "Unlink")}
          message={
            asking.action === "renew"
              ? t("Khoá cũ sẽ hết hiệu lực. Bạn phải dán khoá mới vào SePay thì giao dịch mới tiếp tục về.", "The old key will stop working. You need to paste the new key into SePay before transactions arrive again.")
              : t("Các khoản chưa ghi của ví này sẽ bị xoá. Giao dịch đã ghi vào sổ vẫn còn nguyên.", "Unrecorded items for this wallet will be deleted. Transactions already in your books stay.")
          }
          action={asking.action === "renew" ? t("Tạo khoá mới", "Create a new key") : t("Huỷ liên kết", "Unlink")}
          danger
          pending={connect.isPending || disconnect.isPending}
          error={connect.error ?? disconnect.error}
          onConfirm={() =>
            asking.action === "renew"
              ? connect.mutate(asking.link.walletId, {
                  onSuccess: (link) => {
                    setAsking(null)
                    setCreated(link)
                  },
                })
              : disconnect.mutate(asking.link.walletId, { onSuccess: closeAsk })
          }
          onClose={closeAsk}
        />
      )}
    </Section>
  )
}
