import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

export default function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;

  // Auth pages that should redirect to dashboard if already logged in
  const isAuthPage =
    pathname === "/login" ||
    pathname === "/forgot-password";

  const isRoot = pathname === "/";

  const isProtectedRoute =
    pathname.startsWith("/dashboard") ||
    pathname.startsWith("/admin-users") ||
    pathname.startsWith("/categories") ||
    pathname.startsWith("/category-groups") ||
    pathname.startsWith("/currencies") ||
    pathname.startsWith("/customers") ||
    pathname.startsWith("/payments") ||
    pathname.startsWith("/permissions") ||
    pathname.startsWith("/profile") ||
    pathname.startsWith("/roles") ||
    pathname.startsWith("/settings") ||
    pathname.startsWith("/subscription-plans");

  // Check for auth token in cookies (set by login)
  const token = request.cookies.get("auth_token")?.value;

  // If logged in user accesses / or auth pages, go to dashboard
  if ((isRoot || isAuthPage) && token) {
    return NextResponse.redirect(new URL("/dashboard", request.url));
  }

  // If not logged in and accessing protected route, go to login
  if (isProtectedRoute && !token) {
    return NextResponse.redirect(new URL("/login", request.url));
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    "/((?!api|_next/static|_next/image|favicon.ico|$).*)",
  ],
};
