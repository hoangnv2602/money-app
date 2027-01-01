"use client"

import { Copy } from "lucide-react"
import { QRCodeSVG } from "qrcode.react"
import { toast } from "sonner"
import { Card, CardTitle } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { formatMoney } from "@/shared/utils/money"
import { systemName } from "@/shared/utils/systemNames"
import { OrderStatus, useReportTransferred, type TransferInfo, type TransferOrder } from "./premium.api"

function Row({ label, value, copy }: { label: string; value: string; copy?: string }) {
  return (
    <div className="flex min-h-11 items-center gap-3 border-b py-1.5 last:border-0">
      <dt className="w-32 shrink-0 text-sm text-muted">{label}</dt>
      <dd className="min-w-0 flex-1 font-medium break-words">{value}</dd>
      {copy && (
        <button
          type="button"
          aria-label={t(`Sao chép ${label.toLowerCase()}`, en`Copy ${label.toLowerCase()}`)}
          className="shrink-0 rounded-lg p-2 text-primary hover:bg-subtle"
          onClick={() =>
            navigator.clipboard.writeText(copy).then(
              () => toast.success(t("Đã sao chép.", "Copied.")),
              () => toast.error(t("Trình duyệt không cho sao chép. Hãy chọn và chép tay.", "Your browser doesn't allow copying. Please select the text and copy it.")),
            )
          }
        >
          <Copy className="size-4" />
        </button>
      )}
    </div>
  )
}

export function TransferCard({
  order,
  account,
  qrContent,
}: {
  order: TransferOrder
  account: NonNullable<TransferInfo["bankAccount"]>
  qrContent?: string | null
}) {
  const report = useReportTransferred()
  const reported = order.status === OrderStatus.Reported

  return (
    <Card>
      <CardTitle>{t(`Chuyển khoản mua ${order.planName}`, en`Bank transfer for ${systemName(order.planName)}`)}</CardTitle>
      {qrContent && (
        <div className="mb-4 flex flex-col items-center gap-2">
          {/* Nền trắng cả khi giao diện tối: nhiều app ngân hàng không đọc được mã đảo màu. */}
          <QRCodeSVG value={qrContent} size={208} marginSize={4} title={t("Mã QR chuyển khoản", "Bank transfer QR code")} className="rounded-xl bg-white" />
          <p className="text-center text-xs text-muted">{t("Quét bằng app ngân hàng, số tiền và nội dung được điền sẵn.", "Scan with your banking app. The amount and reference are filled in for you.")}</p>
        </div>
      )}
      <dl>
        <Row label={t("Ngân hàng", "Bank")} value={account.bankName} />
        <Row label={t("Số tài khoản", "Account number")} value={account.accountNumber} copy={account.accountNumber} />
        <Row label={t("Chủ tài khoản", "Account holder")} value={account.accountName} />
        <Row label={t("Số tiền", "Amount")} value={formatMoney(order.amount, "VND")} copy={String(order.amount)} />
        <Row label={t("Nội dung", "Reference")} value={order.code} copy={order.code} />
      </dl>
      <p className="mt-4 text-sm text-muted">{t("Ghi đúng nội dung chuyển khoản. Đó là cách duy nhất để biết khoản tiền này của bạn.", "Enter the reference exactly. It's the only way we can tell this payment is yours.")}</p>
      {report.error && (
        <p role="alert" className="mt-3 text-sm text-expense">
          {errorMessage(report.error)}
        </p>
      )}
      {reported ? (
        <p role="status" className="mt-4 rounded-xl bg-primary/10 px-3.5 py-2.5 text-sm">
          {t("Đang chờ xác nhận. Gói sẽ tự mở sau khi chúng tôi thấy tiền về, bạn có thể đóng trang này.", "Waiting for confirmation. Your plan opens once we see the payment. You can close this page.")}
        </p>
      ) : (
        <Button className="mt-4 h-11 w-full" disabled={report.isPending} onClick={() => report.mutate(order.id)}>
          {t("Tôi đã chuyển khoản", "I've made the transfer")}
        </Button>
      )}
    </Card>
  )
}
