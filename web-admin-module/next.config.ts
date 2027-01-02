import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Chỉ bật khi đóng gói Docker: `next start` ở máy không chạy được với kiểu này.
  output: process.env.NEXT_OUTPUT === "standalone" ? "standalone" : undefined,
};

export default nextConfig;
