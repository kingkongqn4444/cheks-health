const API_BASE = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/api/v1';

class AdminApi {
  private token: string | null = null;

  setToken(token: string) {
    this.token = token;
  }

  private async fetch<T>(path: string, options?: RequestInit): Promise<T> {
    const res = await fetch(`${API_BASE}${path}`, {
      ...options,
      headers: {
        'Content-Type': 'application/json',
        ...(this.token ? { Authorization: `Bearer ${this.token}` } : {}),
        ...options?.headers,
      },
    });
    if (!res.ok) throw new Error(`API error: ${res.status}`);
    return res.json() as Promise<T>;
  }

  getDashboard() {
    return this.fetch<{ totalUsers: number; todayBookings: number; activeBookings: number; completedBookings: number }>('/admin/dashboard');
  }

  getUsers(page = 1, search?: string) {
    const params = new URLSearchParams({ page: String(page) });
    if (search) params.set('search', search);
    return this.fetch<{ items: any[]; total: number }>(`/admin/users?${params}`);
  }

  getBookings(page = 1, status?: string) {
    const params = new URLSearchParams({ page: String(page) });
    if (status) params.set('status', status);
    return this.fetch<{ items: any[]; total: number }>(`/admin/bookings?${params}`);
  }

  getTechnicians() {
    return this.fetch<any[]>('/admin/technicians');
  }
}

export const adminApi = new AdminApi();
