import { EventPage } from "@/modules/events"
import { SearchResults } from "@/modules/transactions"
import { pageTitle, serverText } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Sự kiện", "Events")

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  return (
    <EventPage id={id}>
      <SearchResults
        filter={{ eventId: id }}
        empty={await serverText(
          "Chưa có giao dịch nào. Khi thêm hoặc sửa giao dịch, chọn sự kiện này ở ô Sự kiện.",
          "No transactions yet. When adding or editing a transaction, choose this event in the Event field.",
        )}
      />
    </EventPage>
  )
}
