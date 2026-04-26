'use client';

import { useEffect, useState } from 'react';
import { adminApi } from '@/lib/api';

interface DashboardStats {
  totalUsers: number;
  todayBookings: number;
  activeBookings: number;
  completedBookings: number;
}

export default function DashboardPage() {
  const [stats, setStats] = useState<DashboardStats | null>(null);

  useEffect(() => {
    adminApi.getDashboard().then(setStats).catch(console.error);
  }, []);

  const cards = stats
    ? [
        { label: 'Người dùng', value: stats.totalUsers, color: 'bg-blue-50 text-blue-700' },
        { label: 'Lịch hẹn hôm nay', value: stats.todayBookings, color: 'bg-green-50 text-green-700' },
        { label: 'Đang hoạt động', value: stats.activeBookings, color: 'bg-yellow-50 text-yellow-700' },
        { label: 'Hoàn thành', value: stats.completedBookings, color: 'bg-purple-50 text-purple-700' },
      ]
    : [];

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Dashboard</h2>
      {!stats ? (
        <p className="text-gray-500">Đang tải...</p>
      ) : (
        <div className="grid grid-cols-4 gap-4">
          {cards.map((card) => (
            <div key={card.label} className={`rounded-xl p-6 ${card.color}`}>
              <p className="text-sm opacity-75">{card.label}</p>
              <p className="text-3xl font-bold mt-2">{card.value}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
