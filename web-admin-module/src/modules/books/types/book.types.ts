export interface Book {
  id: string;
  name: string;
  description?: string;
  price?: number;
  stock?: number;
  isDefault?: boolean;
  isActive?: boolean;
  createdAt: string;
}