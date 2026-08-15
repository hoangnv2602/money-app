export interface Category {
  id: string;
  name: string;
  description?: string;
  icon?: string;
  transactionType?: number;
  parentId?: string;
  isActive?: boolean;
  createdAt: string;
}