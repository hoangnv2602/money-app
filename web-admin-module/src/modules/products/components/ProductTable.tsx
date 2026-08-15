"use client";

import type { Product } from "@/modules/products/types";

interface ProductTableProps {
  data: Product[];
  columns: any[];
  isLoading?: boolean;
  onEdit: (product: Product) => void;
  onDelete: (product: Product) => void;
}

export function ProductTable({ data, columns, isLoading, onEdit, onDelete }: ProductTableProps) {
  return null; // Table is rendered by DataTable; this component is kept for consistency
}

export type { ProductTableProps };