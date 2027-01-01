import { SettingsPage } from "@/modules/settings"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Cài đặt", "Settings")

export default function Page() {
  return <SettingsPage />
}
