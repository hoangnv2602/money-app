"use client"

import { useQuery } from "@tanstack/react-query"
import { useCallback } from "react"
import { http } from "@/shared/lib/http"
import type { Transaction } from "./transactions.api"

/** Ảnh cần kèm token nên không đặt thẳng địa chỉ API vào thẻ img được. */
function Photo({ transactionId, photoId, label }: { transactionId: string; photoId: string; label: string }) {
  const { data, error, refetch } = useQuery({
    queryKey: ["photo", photoId],
    queryFn: () => http.getBlob(`/transactions/${transactionId}/photos/${photoId}`),
    staleTime: Infinity,
  })
  const show = useCallback(
    (link: HTMLAnchorElement) => {
      if (!data) return
      const url = URL.createObjectURL(data)
      link.href = url
      link.querySelector("img")!.src = url
      return () => URL.revokeObjectURL(url)
    },
    [data],
  )

  const box = "size-20 overflow-hidden rounded-xl border"
  if (error) {
    return (
      <button type="button" onClick={() => void refetch()} className={`${box} text-xs text-muted`}>
        Tải lại ảnh
      </button>
    )
  }
  if (!data) return <div className={`${box} animate-pulse`} />
  return (
    <a ref={show} target="_blank" rel="noreferrer" className={box}>
      {/* eslint-disable-next-line @next/next/no-img-element -- ảnh nằm trong bộ nhớ, next/image không tối ưu được */}
      <img alt={label} className="size-full object-cover" />
    </a>
  )
}

export function TransactionPhotos({ tx }: { tx: Transaction }) {
  if (!tx.photoIds.length) return null
  return (
    <div>
      <p className="mb-2 text-sm font-medium">Ảnh</p>
      <div className="flex flex-wrap gap-2">
        {tx.photoIds.map((id, index) => (
          <Photo key={id} transactionId={tx.id} photoId={id} label={`Ảnh ${index + 1}/${tx.photoIds.length}`} />
        ))}
      </div>
      <p className="mt-2 text-xs text-muted">Thêm hoặc bỏ ảnh trên app điện thoại.</p>
    </div>
  )
}
