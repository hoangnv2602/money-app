import type { Metadata } from "next"
import { AssistantPage } from "@/modules/assistant"

export const metadata: Metadata = { title: "Trợ lý AI" }

export default function Page() {
  return <AssistantPage />
}
