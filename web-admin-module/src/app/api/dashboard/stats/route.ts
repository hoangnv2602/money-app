import { NextResponse } from "next/server"

// Mock data for dashboard - replace with actual API call when backend is ready
const mockStats = {
  totalCustomers: 1250,
  totalRevenue: 45890,
  totalBooks: 342,
  activeSubscriptions: 89,
  recentSubscriptions: [
    {
      id: "1",
      customerName: "Nguyễn Văn A",
      planName: "Premium Monthly",
      status: "active",
      startDate: "2026-05-10",
    },
    {
      id: "2",
      customerName: "Trần Thị B",
      planName: "Basic Yearly",
      status: "active",
      startDate: "2026-05-09",
    },
    {
      id: "3",
      customerName: "Lê Văn C",
      planName: "Premium Monthly",
      status: "pending",
      startDate: "2026-05-08",
    },
  ],
  topCategories: [
    { id: "1", name: "Ăn uống", bookCount: 45 },
    { id: "2", name: "Di chuyển", bookCount: 38 },
    { id: "3", name: "Mua sắm", bookCount: 32 },
    { id: "4", name: "Giải trí", bookCount: 28 },
    { id: "5", name: "Y tế", bookCount: 15 },
  ],
}

export async function GET() {
  // TODO: Replace with actual API call when backend dashboard endpoint is ready
  // const response = await fetch(`${process.env.API_BASE_URL}/api/dashboard/stats`, {
  //   headers: {
  //     Authorization: `Bearer ${token}`,
  //   },
  // })
  // return response.json()

  return NextResponse.json(mockStats)
}
