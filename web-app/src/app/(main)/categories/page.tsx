import type { Metadata } from "next"
import { CategoriesPage } from "@/modules/categories"

export const metadata: Metadata = { title: "Danh mục" }

export default function Page() {
  return <CategoriesPage />
}
