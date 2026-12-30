export interface Currency {
  id: string;
  code: string;
  name: string;
  symbol: string;
  isActive: boolean;
  sortOrder?: number | null;
  createdAt: string;
}
