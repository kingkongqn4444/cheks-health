'use client';

import { useEffect, useState } from 'react';
import { adminApi } from '@/lib/api';

export default function BookingsPage() {
  const [data, setData] = useState<{ items: any[]; total: number } | null>(null);
  const [status, setStatus] = useState<string>('');

  useEffect(() => {
    adminApi.getBookings(1, status || undefined).then(setData).catch(console.error);
  }, [status]);

  const statuses = ['', 'pending', 'confirmed', 'arriving', 'sampling', 'completed', 'cancelled'];
  const statusLabels: Record<string, string> = {
    '': 'Tất cả', pending: 'Chờ', confirmed: 'Đã xác nhận',
    arriving: 'Đang đến', sampling: 'Lấy mẫu', completed: 'Hoàn thành', cancelled: 'Đã hủy',
  };

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Lịch hẹn ({data?.total ?? 0})</h2>
      <div className="flex gap-2 mb-4">
        {statuses.map((s) => (
          <button
            key={s}
            onClick={() => setStatus(s)}
            className={`px-3 py-1 rounded-full text-sm ${status === s ? 'bg-blue-600 text-white' : 'bg-gray-100'}`}
          >
            {statusLabels[s]}
          </button>
        ))}
      </div>
      <div className="bg-white rounded-xl border">
        <table className="w-full text-sm">
          <thead className="border-b bg-gray-50">
            <tr>
              <th className="text-left p-3">ID</th>
              <th className="text-left p-3">Gói</th>
              <th className="text-left p-3">Ngày</th>
              <th className="text-left p-3">Giờ</th>
              <th className="text-left p-3">Trạng thái</th>
              <th className="text-right p-3">Giá</th>
            </tr>
          </thead>
          <tbody>
            {data?.items.map((b: any) => (
              <tr key={b.id} className="border-b hover:bg-gray-50">
                <td className="p-3 font-mono text-xs">{b.id.slice(0, 8)}</td>
                <td className="p-3">{b.package?.nameVi ?? '-'}</td>
                <td className="p-3">{new Date(b.scheduledDate).toLocaleDateString('vi')}</td>
                <td className="p-3">{b.timeSlot}</td>
                <td className="p-3"><StatusBadge status={b.status} /></td>
                <td className="p-3 text-right">{Number(b.totalPrice).toLocaleString('vi')}đ</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

function StatusBadge({ status }: { status: string }) {
  const colors: Record<string, string> = {
    pending: 'bg-gray-100 text-gray-700', confirmed: 'bg-blue-100 text-blue-700',
    arriving: 'bg-yellow-100 text-yellow-700', sampling: 'bg-orange-100 text-orange-700',
    completed: 'bg-green-100 text-green-700', cancelled: 'bg-red-100 text-red-700',
  };
  return <span className={`px-2 py-1 rounded-full text-xs ${colors[status] || ''}`}>{status}</span>;
}
