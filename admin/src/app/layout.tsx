import "../types/auth.css";
import "./globals.css";

export const metadata = {
  title: "WeIntern",
  description: "WeIntern Admin Portal",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}