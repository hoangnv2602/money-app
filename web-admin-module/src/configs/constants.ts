import type { NavIconName } from '@/modules/categories/components/NavIcon';

export const APP_NAME = 'Chi Gọn Quản trị';
export const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:5177';

export interface NavItem {
  title: string;
  icon: NavIconName;
  href?: string;
  /** Quyền cần có để vào trang, trùng tên trong `PermissionDefinitions` bên api/. */
  permission?: string;
  children?: { title: string; href: string; permission: string }[];
}

export const NAV_ITEMS: NavItem[] = [
  {
    title: 'Tổng quan',
    href: '/dashboard',
    permission: 'dashboard.view',
    icon: 'overview',
  },
  {
    title: 'Khách hàng',
    href: '/customers',
    permission: 'customers.view',
    icon: 'customers',
  },
  {
    title: 'Nội dung',
    icon: 'categories',
    children: [
      { title: 'Danh mục', href: '/categories', permission: 'categories.view' },
      { title: 'Nhóm danh mục', href: '/category-groups', permission: 'categories.view' },
    ],
  },
  {
    title: 'Tài chính',
    icon: 'wallets',
    children: [
      { title: 'Gói đăng ký', href: '/subscription-plans', permission: 'subscription-plans.view' },
      { title: 'Đơn chuyển khoản', href: '/payments', permission: 'payments.view' },
      { title: 'Đơn vị tiền tệ', href: '/currencies', permission: 'currencies.view' },
    ],
  },
  {
    title: 'Quản trị viên',
    icon: 'admins',
    children: [
      { title: 'Tài khoản quản trị', href: '/admin-users', permission: 'admin-users.view' },
      { title: 'Vai trò', href: '/roles', permission: 'roles.view' },
      { title: 'Quyền', href: '/permissions', permission: 'permissions.view' },
    ],
  },
];

export const SUBSCRIPTION_STATUSES = [
  { label: 'Đang hoạt động', value: 'active' },
  { label: 'Đã huỷ', value: 'cancelled' },
  { label: 'Đã hết hạn', value: 'expired' },
];

export const DEFAULT_PAGE_SIZE = 10;
export const DATE_FORMAT = 'YYYY-MM-DD';
export const DATETIME_FORMAT = 'YYYY-MM-DD HH:mm:ss';