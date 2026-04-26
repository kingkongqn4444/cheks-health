import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'Cheks Admin',
  description: 'Cheks Health Ecosystem - Admin Dashboard',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="vi">
      <body className="bg-gray-50 min-h-screen">
        <div className="flex">
          <Sidebar />
          <main className="flex-1 p-6">{children}</main>
        </div>
      </body>
    </html>
  );
}

function Sidebar() {
  const links = [
    { href: '/', label: 'Dashboard', icon: '📊' },
    { href: '/bookings', label: 'Lịch hẹn', icon: '📅' },
    { href: '/users', label: 'Người dùng', icon: '👥' },
    { href: '/technicians', label: 'Kỹ thuật viên', icon: '🔬' },
    { href: '/packages', label: 'Gói dịch vụ', icon: '📦' },
  ];

  return (
    <aside className="w-60 bg-white border-r min-h-screen p-4">
      <h1 className="text-xl font-bold text-blue-600 mb-8">Cheks Admin</h1>
      <nav className="space-y-1">
        {links.map((link) => (
          <a
            key={link.href}
            href={link.href}
            className="flex items-center gap-3 px-3 py-2 rounded-lg hover:bg-gray-100 text-gray-700"
          >
            <span>{link.icon}</span>
            <span>{link.label}</span>
          </a>
        ))}
      </nav>
    </aside>
  );
}
