"use client"

import { useEffect, useState } from "react"
import { http } from "@/shared/lib"
import { StatsCard } from "../components/StatsCard"
import { RecentSubscriptionsCard } from "../components/RecentSubscriptionsCard"
import { TopCategoriesCard } from "../components/TopCategoriesCard"
import { Users, DollarSign, BookOpen, CreditCard } from "lucide-react"

interface DashboardStats {
  totalCustomers: number
  totalRevenue: number
  totalBooks: number
  activeSubscriptions: number
  recentSubscriptions: Array<{
    id: string
    customerName: string
    planName: string
    status: string
    startDate: string
  }>
  topCategories: Array<{
    id: string
    name: string
    bookCount: number
  }>
}

export function DashboardPage() {
  const [stats, setStats] = useState<DashboardStats | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    let active = true

    const loadStats = async () => {
      try {
        const data = await http.get<DashboardStats>("/api/dashboard/stats")
        if (active) setStats(data)
      } catch (error) {
        console.error("Failed to load stats:", error)
      } finally {
        if (active) setIsLoading(false)
      }
    }

    loadStats()

    return () => {
      active = false
    }
  }, [])

  if (isLoading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold">Dashboard</h1>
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
          value={`$${(stats?.totalRevenue || 0).toLocaleString()}`}
          icon={DollarSign}
          description="Total revenue to date"
        />
        <StatsCard
          title="Total Books"
          value={stats?.totalBooks || 0}
          icon={BookOpen}
          description="Books in library"
        />
        <StatsCard
          title="Active Subscriptions"
          value={stats?.activeSubscriptions || 0}
          icon={CreditCard}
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
