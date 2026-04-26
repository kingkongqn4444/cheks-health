'use client';

import { useEffect, useState } from 'react';
import { adminApi } from '@/lib/api';

export default function UsersPage() {
  const [data, setData] = useState<{ items: any[]; total: number } | null>(null);
  const [search, setSearch] = useState('');

  useEffect(() => {
    const timer = setTimeout(() => {
      adminApi.getUsers(1, search || undefined).then(setData).catch(console.error);
    }, 300);
    return () => clearTimeout(timer);
  }, [search]);

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Người dùng ({data?.total ?? 0})</h2>
      <input
        type="text"
        placeholder="Tìm theo tên hoặc SĐT..."
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        className="w-full max-w-md px-4 py-2 border rounded-lg mb-4"
      />
      <div className="bg-white rounded-xl border">
        <table className="w-full text-sm">
          <thead className="border-b bg-gray-50">
            <tr>
              <th className="text-left p-3">Họ tên</th>
              <th className="text-left p-3">SĐT</th>
              <th className="text-left p-3">Vai trò</th>
              <th className="text-left p-3">Trạng thái</th>
              <th className="text-left p-3">Ngày tạo</th>
            </tr>
          </thead>
          <tbody>
            {data?.items.map((u: any) => (
              <tr key={u.id} className="border-b hover:bg-gray-50">
                <td className="p-3 font-medium">{u.fullName}</td>
                <td className="p-3">{u.phone}</td>
                <td className="p-3 capitalize">{u.role}</td>
                <td className="p-3">
                  <span className={`px-2 py-1 rounded-full text-xs ${u.isActive ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'}`}>
                    {u.isActive ? 'Active' : 'Inactive'}
                  </span>
                </td>
                <td className="p-3 text-gray-500">{new Date(u.createdAt).toLocaleDateString('vi')}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
