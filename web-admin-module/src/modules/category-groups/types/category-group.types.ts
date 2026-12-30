export interface CategoryGroup {
  id: string;
  name: string;
  categories?: { id: string; name: string }[];
  createdAt: string;
}