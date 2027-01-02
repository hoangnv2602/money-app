/** Khớp `CategoryDto` bên api/. */
export interface Category {
  id: string;
  isSystem: boolean;
  name: string;
  icon: string;
  color: string;
  categoryGroupId: string;
  categoryGroupName?: string;
  parentCategoryId?: string;
  parentCategoryName?: string;
  transactionType: number;
  isActive: boolean;
}
