'use client';

import { Card, CardContent, CardHeader, CardTitle } from '@/shared/ui/card';
import { Badge } from '@/shared/ui/badge';
import { TrendingUp } from 'lucide-react';

const STATUS_LABELS: Record<string, string> = { Active: "Đang dùng", Expired: "Đã hết hạn", Cancelled: "Đã huỷ" }

interface RecentSubscription {
  id: string;
  customerName: string;
  planName: string;
  status: string;
  startDate: string;
}

interface RecentSubscriptionsCardProps {
  subscriptions: RecentSubscription[];
}

export function RecentSubscriptionsCard({ subscriptions }: RecentSubscriptionsCardProps) {
  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <TrendingUp className="h-5 w-5 text-primary" />
          Gói đăng ký gần đây
        </CardTitle>
      </CardHeader>
      <CardContent>
        {subscriptions.length === 0 ? (
          <p className="text-sm text-muted-foreground">Chưa có ai đăng ký gói</p>
        ) : (
          <div className="space-y-4">
            {subscriptions.map((sub) => (
              <div key={sub.id} className="flex items-center justify-between">
                <div className="space-y-1">
                  <p className="text-sm font-medium">{sub.customerName}</p>
                  <p className="text-xs text-muted-foreground">{sub.planName}</p>
                </div>
                <Badge variant={sub.status === 'Active' ? 'default' : 'secondary'}>
                  {STATUS_LABELS[sub.status] ?? sub.status}
                </Badge>
              </div>
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
