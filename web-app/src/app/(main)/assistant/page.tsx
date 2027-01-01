import { AssistantPage } from "@/modules/assistant"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Trợ lý AI", "AI assistant")

export default function Page() {
  return <AssistantPage />
}
