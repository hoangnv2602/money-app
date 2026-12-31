"use client"

import { StatsCard } from "../components/StatsCard"
import { RecentSubscriptionsCard } from "../components/RecentSubscriptionsCard"
import { TopCategoriesCard } from "../components/TopCategoriesCard"
import { Users, Banknote, ArrowLeftRight, CreditCard } from "lucide-react"
import { useDashboardStats } from "../hooks"
import { formatPrice } from "@/modules/subscription-plans/utils"

export function DashboardPage() {
  const { data: stats, isLoading, isError, error } = useDashboardStats()

  if (isLoading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
      </div>
    )
  }

  if (isError) {
    return (
      <div className="flex items-center justify-center h-64">
        <p className="text-sm text-destructive">
          Không tải được số liệu: {error instanceof Error ? error.message : "lỗi không xác định"}
        </p>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">Dashboard</h1>
        <p className="text-sm text-muted-foreground mt-0.5">Overview of your application</p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <StatsCard
          title="Total Customers"
          value={stats?.totalCustomers || 0}
          icon={Users}
          description="Registered customers"
        />
        <StatsCard
          title="Total Revenue"
          value={formatPrice(stats?.totalRevenue || 0)}
          icon={Banknote}
          tone="success"
          description="Total revenue to date"
        />
        <StatsCard
          title="Total Transactions"
          value={stats?.totalTransactions || 0}
          icon={ArrowLeftRight}
          tone="warning"
          description="Transactions recorded"
        />
        <StatsCard
          title="Active Subscriptions"
          value={stats?.activeSubscriptions || 0}
          icon={CreditCard}
          tone="violet"
          description="Currently active"
        />
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <RecentSubscriptionsCard subscriptions={stats?.recentSubscriptions || []} />
        <TopCategoriesCard categories={stats?.topCategories || []} />
      </div>
    </div>
  )
}
