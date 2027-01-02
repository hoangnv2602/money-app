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
  icon: string;
  /** Số giao dịch thuộc danh mục — category gắn với giao dịch, không gắn với sổ. */
  transactionCount: number;
}

export interface DashboardStats {
  totalCustomers: number;
  totalRevenue: number;
  /** Tổng số giao dịch. Trường này từng tên là `totalBooks` — mô hình Book đã bị thay
   * bằng Wallet + Transaction nên API không còn trả tên cũ, ô đó luôn hiện 0. */
  totalTransactions: number;
  activeSubscriptions: number;
  recentSubscriptions: RecentSubscription[];
  topCategories: TopCategory[];
}
