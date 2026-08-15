export interface RecentSubscription {
  id: string;
  customerName: string;
  planName: string;
  status: string;
  startDate: string;
}

export interface TopCategory {
  id: string;
  name: string;
  /** Số giao dịch thuộc danh mục — category gắn với giao dịch, không gắn với sổ. */
  transactionCount: number;
}

export interface DashboardStats {
  totalCustomers: number;
  totalRevenue: number;
  totalBooks: number;
  activeSubscriptions: number;
  recentSubscriptions: RecentSubscription[];
  topCategories: TopCategory[];
}
