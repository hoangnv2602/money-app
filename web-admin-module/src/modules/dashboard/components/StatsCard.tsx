'use client';

import { Card } from '@/shared/ui/card';
import { cn } from '@/shared/utils';
import { LucideIcon } from 'lucide-react';

const TONES = {
  primary: 'bg-primary/10 text-primary',
  success: 'bg-success/10 text-success',
  warning: 'bg-warning/10 text-warning',
  violet: 'bg-violet-500/10 text-violet-600 dark:text-violet-300',
};

interface StatsCardProps {
  title: string;
  value: string | number;
  icon: LucideIcon;
  description?: string;
  tone?: keyof typeof TONES;
}

/** Cùng dáng với ô ví trên trang chủ của app: icon trong ô màu nhạt, nhãn nhỏ, số đậm. */
export function StatsCard({ title, value, icon: Icon, description, tone = 'primary' }: StatsCardProps) {
  return (
    <Card className="min-w-0 p-4">
      <span aria-hidden className={cn('grid size-10 place-items-center rounded-xl', TONES[tone])}>
        <Icon className="size-5" />
      </span>
      <p className="mt-3 text-sm text-muted-foreground">{title}</p>
      <p className="text-2xl font-bold wrap-anywhere">{value}</p>
      {description && <p className="mt-0.5 text-xs text-muted-foreground">{description}</p>}
    </Card>
  );
}
