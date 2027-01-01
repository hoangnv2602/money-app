import { CategoriesPage } from "@/modules/categories"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Danh mục", "Categories")

export default function Page() {
  return <CategoriesPage />
}
