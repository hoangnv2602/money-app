import type { Metadata } from "next";
import localFont from "next/font/local";
import { ThemeProvider } from "next-themes";
import { QueryProvider } from "@/core/providers/QueryProvider";
import { Toaster } from "@/shared/ui/sonner";
import "@/styles/globals.css";

const roboto = localFont({
  variable: "--font-roboto",
  src: [
    { path: "../fonts/Roboto-Regular.ttf", weight: "400" },
    { path: "../fonts/Roboto-Medium.ttf", weight: "500" },
    { path: "../fonts/Roboto-Bold.ttf", weight: "700" },
  ],
});

export const metadata: Metadata = {
  title: "Supper App Admin",
  description: "Admin Dashboard for Supper App",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" suppressHydrationWarning className={`${roboto.variable} h-full antialiased`}>
      <body className="min-h-full flex flex-col">
        <ThemeProvider attribute="class" defaultTheme="light" enableSystem={false}>
          <QueryProvider>
            {children}
            <Toaster />
          </QueryProvider>
        </ThemeProvider>
      </body>
    </html>
  );
}
