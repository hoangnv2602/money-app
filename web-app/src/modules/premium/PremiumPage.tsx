"use client"

import { Check } from "lucide-react"
import { useAssistantStatus } from "@/modules/assistant"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { Button } from "@/shared/ui/button"
import { formatMoney } from "@/shared/utils/money"
import { OrderStatus, useCreateOrder, useMySubscription, usePlans, useTransferInfo, type Plan } from "./premium.api"
import { TransferCard } from "./TransferCard"

const duration = (days: number) => (days >= 365 ? "năm" : days >= 28 && days <= 31 ? "tháng" : `${days} ngày`)

function PlanCard({ plan, current, disabled, onBuy }: { plan: Plan; current: boolean; disabled: boolean; onBuy: () => void }) {
  const price = plan.discountedPrice ?? plan.price
  const hasAi = useAssistantStatus().data?.isAvailable
  const perks = [
    `${plan.maxDevices} thiết bị cùng lúc`,
    "Không giới hạn số ví",
    "Tự tạo danh mục chi",
    "Tự nhận giao dịch từ ngân hàng",
    ...(hasAi ? ["Quét hoá đơn và trợ lý AI"] : []),
  ]
  return (
    <Card className="flex flex-col gap-4">
      <div>
        <h2 className="font-bold">{plan.name}</h2>
        <p className="mt-1 text-2xl font-bold">
          {formatMoney(price, "VND")}
          <span className="text-sm font-normal text-muted"> / {duration(plan.durationDays)}</span>
        </p>
        {price < plan.price && <p className="text-sm text-muted line-through">{formatMoney(plan.price, "VND")}</p>}
        {plan.description && <p className="mt-1 text-sm text-muted">{plan.description}</p>}
      </div>
      <ul className="flex flex-col gap-2 text-sm">
        {perks.map((perk) => (
          <li key={perk} className="flex items-center gap-2">
            <Check className="size-4 shrink-0 text-income" /> {perk}
          </li>
        ))}
      </ul>
      <Button className="mt-auto h-11" variant={current ? "outline" : "primary"} disabled={disabled || current} onClick={onBuy}>
        {current ? "Đang chọn" : "Chọn gói này"}
      </Button>
    </Card>
  )
}

export function PremiumPage() {
  const plans = usePlans()
  const info = useTransferInfo()
  const { data: subscription } = useMySubscription()
  const create = useCreateOrder()

  return (
    <>
      <PageHeader title="Gói Premium" />
      {subscription && (
        <Card className="mb-6">
          <p className="text-sm text-muted">Đang dùng</p>
          <p className="font-bold">{subscription.planName}</p>
          <p className="text-sm text-muted">
            Đến hết ngày {new Date(subscription.endDate).toLocaleDateString("vi-VN")}. Mua thêm thì cộng nối tiếp, không mất ngày còn lại.
          </p>
        </Card>
      )}
      <QueryView query={plans}>
        {(list) => (
          <QueryView query={info}>
            {({ bankAccount, latestOrder, qrContent }) => {
              if (!bankAccount || list.length === 0) {
                return (
                  <Card>
                    <Empty>Web hiện chưa nhận thanh toán. Bạn quay lại sau nhé.</Empty>
                  </Card>
                )
              }
              const open =
                latestOrder?.status === OrderStatus.Pending || latestOrder?.status === OrderStatus.Reported ? latestOrder : null
              return (
                <div className="grid items-start gap-6 xl:grid-cols-[1fr_26rem]">
                  <div className="flex flex-col gap-3">
                    {latestOrder?.status === OrderStatus.Rejected && (
                      <p role="status" className="rounded-xl bg-expense/10 px-3.5 py-2.5 text-sm">
                        Chưa thấy tiền của đơn {latestOrder.code}. Nếu bạn đã chuyển, hãy liên hệ hỗ trợ và đưa mã này.
                      </p>
                    )}
                    {create.error && (
                      <p role="alert" className="text-sm text-expense">
                        {errorMessage(create.error)}
                      </p>
                    )}
                    <div className="grid gap-4 sm:grid-cols-2">
                      {list.map((plan) => (
                        <PlanCard
                          key={plan.id}
                          plan={plan}
                          current={open?.subscriptionPlanId === plan.id}
                          disabled={create.isPending || open?.status === OrderStatus.Reported}
                          onBuy={() =>
                            create.mutate(plan.id, {
                              // Màn hẹp: số tài khoản nằm trên danh sách gói, phải kéo khách lên tới đó.
                              onSuccess: () => window.scrollTo({ top: 0, behavior: "smooth" }),
                            })
                          }
                        />
                      ))}
                    </div>
                  </div>
                  {open && (
                    <div className="order-first xl:order-none">
                      <TransferCard key={open.id} order={open} account={bankAccount} qrContent={qrContent} />
                    </div>
                  )}
                </div>
              )
            }}
          </QueryView>
        )}
      </QueryView>
    </>
  )
}
