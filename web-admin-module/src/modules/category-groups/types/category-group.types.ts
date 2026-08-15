export interface CategoryGroup {
  id: string;
  name: string;
  description?: string;
  categories?: { id: string; name: string }[];
  isActive?: boolean;
  createdAt: string;
}