import type { Metadata } from "next"
import { LegalPage, legalLanguage, TERMS, type LegalPageProps } from "@/modules/legal"

export async function generateMetadata({ searchParams }: LegalPageProps): Promise<Metadata> {
  return { title: TERMS[await legalLanguage(searchParams)].title }
}

export default function Page({ searchParams }: LegalPageProps) {
  return <LegalPage text={TERMS} path="/terms" searchParams={searchParams} />
}
