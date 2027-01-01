export const APP_NAME = 'Supper App Quản trị';
export const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:5177';

export const NAV_ITEMS = [
  {
    title: 'Tổng quan',
    href: '/dashboard',
    icon: 'LayoutDashboard',
  },
  {
    title: 'Khách hàng',
    href: '/customers',
    icon: 'Users',
  },
  {
    title: 'Nội dung',
    icon: 'Folder',
    children: [
      { title: 'Danh mục', href: '/categories' },
      { title: 'Nhóm danh mục', href: '/category-groups' },
    ],
  },
  {
    title: 'Tài chính',
    icon: 'Wallet',
    children: [
      { title: 'Gói đăng ký', href: '/subscription-plans' },
      { title: 'Đơn chuyển khoản', href: '/payments' },
      { title: 'Đơn vị tiền tệ', href: '/currencies' },
    ],
  },
  {
    title: 'Quản trị viên',
    icon: 'Shield',
    children: [
      { title: 'Tài khoản quản trị', href: '/admin-users' },
      { title: 'Vai trò', href: '/roles' },
      { title: 'Quyền', href: '/permissions' },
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