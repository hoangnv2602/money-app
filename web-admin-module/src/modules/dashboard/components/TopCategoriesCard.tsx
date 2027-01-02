'use client';

import { Card, CardContent, CardHeader, CardTitle } from '@/shared/ui/card';
import { BarChart3 } from 'lucide-react';
import { CategoryIcon } from '@/modules/categories';

interface TopCategory {
  id: string;
  name: string;
  icon: string;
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
                <span className="flex items-center gap-3 text-sm font-medium">
                  <CategoryIcon icon={cat.icon} name={cat.name} className="size-8" />
                  {cat.name}
                </span>
                <span className="text-sm text-muted-foreground">{cat.transactionCount} giao dịch</span>
              </div>
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  );
}
