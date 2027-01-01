'use client';

import { Card, CardContent, CardHeader, CardTitle } from '@/shared/ui/card';
import { BarChart3 } from 'lucide-react';

interface TopCategory {
  id: string;
  name: string;
  transactionCount: number;
}

interface TopCategoriesCardProps {
  categories: TopCategory[];
}

export function TopCategoriesCard({ categories }: TopCategoriesCardProps) {
  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <BarChart3 className="h-5 w-5 text-primary" />
          Danh mục dùng nhiều nhất
        </CardTitle>
      </CardHeader>
      <CardContent>
        {categories.length === 0 ? (
          <p className="text-sm text-muted-foreground">Chưa có dữ liệu</p>
        ) : (
          <div className="space-y-4">
            {categories.map((cat) => (
              <div key={cat.id} className="flex items-center justify-between">
                <span className="text-sm font-medium">{cat.name}</span>
                <span className="text-sm text-muted-foreground">{cat.transactionCount} giao dịch</span>
              </div>
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
