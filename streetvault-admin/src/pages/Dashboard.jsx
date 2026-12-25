import { useEffect, useState } from 'react';
import api from '../api/client';

export default function Dashboard() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    api.get('/admin/dashboard')
      .then((res) => setData(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <p>Loading...</p>;
  if (error) return <p style={{ color: 'red' }}>{error}</p>;

  const cards = [
    { label: 'Active Products', value: data.active_products },
    { label: 'Low Stock', value: data.low_stock },
    { label: 'New Orders', value: data.new_orders },
    { label: 'Processing', value: data.processing_orders },
    { label: 'Revenue', value: `Rp ${Number(data.revenue).toLocaleString('id-ID')}` },
  ];

  return (
    <div>
      <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 24 }}>Dashboard</h1>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: 16 }}>
        {cards.map((c) => (
          <div key={c.label} style={{
            background: '#fff', padding: 20, borderRadius: 10,
            border: '1px solid #eee',
          }}>
            <div style={{ fontSize: 12, color: '#777', marginBottom: 8 }}>{c.label}</div>
            <div style={{ fontSize: 22, fontWeight: 700 }}>{c.value}</div>
          </div>
        ))}
      </div>
    </div>
  );
}