import type { Book } from "../types";

/**
 * Check if book is in stock
 */
export function isInStock(book: Book): boolean {
  return (book.stock || 0) > 0;
}

/**
 * Get stock status label
 */
export function getStockLabel(book: Book): string {
  const stock = book.stock || 0;
  if (stock === 0) return "Out of stock";
  if (stock < 10) return "Low stock";
  return "In stock";
}

/**
 * Check if book is a default book
 */
export function isDefaultBook(book: Book): boolean {
  return book.isDefault ?? false;
}