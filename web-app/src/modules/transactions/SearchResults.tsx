"use client"

import type { ReactNode } from "react"
import { useUrlFilters } from "@/shared/components/MonthNav"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { Pager } from "./Pager"
import { TransactionList } from "./TransactionList"
import { useSearch, type SearchFilter } from "./search.api"

/** Danh sách theo điều kiện, số trang nằm trên địa chỉ. */
export function SearchResults({ filter, empty }: { filter: SearchFilter; empty: ReactNode }) {
  const { params, set } = useUrlFilters()
  const page = Math.max(1, Number(params.get("page")) || 1)
  const query = useSearch(filter, page)

  return (
    <QueryView query={query} rows={8}>
      {({ items, total }) =>
        total === 0 ? (
          <Card>
            <Empty>{empty}</Empty>
          </Card>
        ) : (
          <>
            <TransactionList items={items} />
            <Pager page={page} total={total} onChange={(next) => set({ page: String(next) })} />
          </>
        )
      }
    </QueryView>
  )
}
