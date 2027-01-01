"use client"

import { useState } from "react"
import { useCurrencies } from "@/modules/wallets"
import { AmountInput } from "@/shared/components/AmountInput"
import { useConvert } from "@/shared/lib/exchangeRate"
import { errorMessage } from "@/shared/lib/http"
import { Button } from "@/shared/ui/button"
import { Select } from "@/shared/ui/field"

/** Tiêu bằng loại tiền khác với ví: quy ra tiền của ví rồi điền vào ô Số tiền. */
export function CurrencyConverter({ currency, onConverted }: { currency: string; onConverted: (amount: string) => void }) {
  const [open, setOpen] = useState(false)
  const [amount, setAmount] = useState("")
  const [picked, setPicked] = useState("")
  const { data } = useCurrencies()
  const convert = useConvert()

  const others = data?.filter((item) => item.code !== currency) ?? []
  const from = others.some((item) => item.code === picked) ? picked : (others[0]?.code ?? "")
  if (others.length === 0) return null

  if (!open) {
    return (
      <button type="button" className="-mt-2 self-start text-sm font-medium text-primary hover:underline" onClick={() => setOpen(true)}>
        Quy đổi từ loại tiền khác
      </button>
    )
  }

  const run = () =>
    convert.mutate(
      { amount: Number(amount), from, to: currency },
      {
        onSuccess: (converted) => {
          onConverted(converted)
          setOpen(false)
        },
      },
    )

  return (
    <div className="-mt-2 flex flex-col gap-2 rounded-xl bg-subtle p-3">
      <div className="flex gap-2">
        <AmountInput aria-label="Số tiền cần quy đổi" value={amount} currency={from} onChange={setAmount} className="min-w-0 flex-1" />
        <Select aria-label="Loại tiền cần quy đổi" className="w-auto" value={from} onChange={(event) => setPicked(event.target.value)}>
          {others.map((item) => (
            <option key={item.code} value={item.code}>
              {item.code}
            </option>
          ))}
        </Select>
        <Button variant="outline" disabled={!(Number(amount) > 0) || convert.isPending} onClick={run}>
          Quy đổi
        </Button>
      </div>
      {convert.error ? (
        <p role="alert" className="text-xs text-expense">{errorMessage(convert.error)}</p>
      ) : (
        <p className="text-xs text-muted">Theo tỉ giá tham khảo, sửa lại được sau khi điền.</p>
      )}
    </div>
  )
}
