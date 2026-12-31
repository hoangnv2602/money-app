export const APP_NAME = 'Supper App Admin';
export const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:5177';

export const NAV_ITEMS = [
  {
    title: 'Dashboard',
    href: '/dashboard',
    icon: 'LayoutDashboard',
  },
  {
    title: 'Customers',
    href: '/customers',
    icon: 'Users',
  },
  {
    title: 'Content',
    icon: 'Folder',
    children: [
      { title: 'Categories', href: '/categories' },
      { title: 'Category Groups', href: '/category-groups' },
    ],
  },
  {
    title: 'Finance',
    icon: 'Wallet',
    children: [
      { title: 'Subscription Plans', href: '/subscription-plans' },
      { title: 'Bank Transfers', href: '/payments' },
      { title: 'Currencies', href: '/currencies' },
    ],
  },
  {
    title: 'Admin Management',
    icon: 'Shield',
    children: [
      { title: 'Admin Users', href: '/admin-users' },
      { title: 'Roles', href: '/roles' },
      { title: 'Permissions', href: '/permissions' },
    ],
  },
];

export const SUBSCRIPTION_STATUSES = [
  { label: 'Active', value: 'active' },
  { label: 'Cancelled', value: 'cancelled' },
  { label: 'Expired', value: 'expired' },
];

export const DEFAULT_PAGE_SIZE = 10;
export const DATE_FORMAT = 'YYYY-MM-DD';
export const DATETIME_FORMAT = 'YYYY-MM-DD HH:mm:ss';