import type { Metadata, Viewport } from "next";
import "./globals.css";\nimport { PwaRegister } from "./pwa-register";

export const metadata: Metadata = {
  title: "ENTUR — Mizo Movies & Series",
  description: "Discover and watch Mizo-dubbed movies and series on ENTUR.",
  applicationName: "ENTUR",
  manifest: "/manifest.webmanifest",
  appleWebApp: { capable: true, statusBarStyle: "black-translucent", title: "ENTUR" },
};

export const viewport: Viewport = {
  themeColor: "#090b10",
  colorScheme: "dark",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body><PwaRegister />{children}</body></html>;
}
