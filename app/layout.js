import Script from 'next/script';
import './globals.css';

export const metadata = {
  title: 'tiktok downloader',
  description: 'download video tiktok tanpa watermark (mp4) dan audio (mp3). gratis, tanpa login.',
};
export const viewport = { themeColor: '#f6f1e7', width: 'device-width', initialScale: 1, viewportFit: 'cover' };

export default function RootLayout({ children }) {
  return (
    <html lang="id">
      <body>
        {children}
        <Script src="/vendor/sakuga/button.js" strategy="afterInteractive" />
        <Script src="/vendor/sakuga/progress.js" strategy="afterInteractive" />
        <Script src="/vendor/sakuga/toast.js" strategy="afterInteractive" />
      </body>
    </html>
  );
}
