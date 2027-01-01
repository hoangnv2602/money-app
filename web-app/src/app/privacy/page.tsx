import type { Metadata } from "next"
import { LegalPage, legalLanguage, PRIVACY, type LegalPageProps } from "@/modules/legal"

export async function generateMetadata({ searchParams }: LegalPageProps): Promise<Metadata> {
  return { title: PRIVACY[await legalLanguage(searchParams)].title }
}

export default function Page({ searchParams }: LegalPageProps) {
  return <LegalPage text={PRIVACY} path="/privacy" searchParams={searchParams} />
}
