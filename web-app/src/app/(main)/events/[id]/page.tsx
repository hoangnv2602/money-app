import type { Metadata } from "next"
import { EventPage } from "@/modules/events"
import { SearchResults } from "@/modules/transactions"

export const metadata: Metadata = { title: "Sự kiện" }

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  return (
    <EventPage id={id}>
      <SearchResults
        filter={{ eventId: id }}
        empty="Chưa có giao dịch nào. Khi thêm hoặc sửa giao dịch, chọn sự kiện này ở ô Sự kiện."
      />
    </EventPage>
  )
}
