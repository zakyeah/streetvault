import { useEffect, useState } from 'react';
import api from '../api/client';

export default function Reports() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [from, setFrom] = useState('');
  const [to, setTo] = useState('');

  const fetchReport = () => {
    setLoading(true);
    api.get('/admin/reports', { params: { from: from || undefined, to: to || undefined } })
      .then((res) => setData(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  };

  useEffect(() => { fetchReport(); }, []);

  return (
    <div>
      <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 24 }}>Reports</h1>

      <div style={{ display: 'flex', gap: 8, marginBottom: 16 }}>
        <input type="date" value={from} onChange={(e) => setFrom(e.target.value)} style={input} />
        <input type="date" value={to} onChange={(e) => setTo(e.target.value)} style={input} />
        <button onClick={fetchReport} style={btnSecondary}>Filter</button>
      </div>

      {error && <div style={errorBox}>{error}</div>}

      {loading ? <p>Loading...</p> : data && (
        <>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: 16, marginBottom: 24 }}>
            <div style={card}>
              <div style={cardLabel}>Total Orders</div>
              <div style={cardValue}>{data.total_orders}</div>
            </div>
            <div style={card}>
              <div style={cardLabel}>Total Revenue</div>
              <div style={cardValue}>Rp {Number(data.total_revenue).toLocaleString('id-ID')}</div>
            </div>
          </div>

          <div style={sectionCard}>
            <h3 style={sectionTitle}>Produk Terlaris</h3>
            <table style={table}>
              <thead>
                <tr>
                  <th style={th}>Produk</th>
                  <th style={th}>Terjual</th>
                  <th style={th}>Total Penjualan</th>
                </tr>
              </thead>
              <tbody>
                {data.best_sellers?.map((b, i) => (
                  <tr key={i}>
                    <td style={td}>{b.product_name}</td>
                    <td style={td}>{b.total_qty}</td>
                    <td style={td}>Rp {Number(b.total_sales).toLocaleString('id-ID')}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div style={sectionCard}>
            <h3 style={sectionTitle}>Stok Menipis (≤ 5)</h3>
            <table style={table}>
              <thead>
                <tr>
                  <th style={th}>Produk</th>
                  <th style={th}>SKU</th>
                  <th style={th}>Ukuran</th>
                  <th style={th}>Warna</th>
                  <th style={th}>Stok</th>
                </tr>
              </thead>
              <tbody>
                {data.low_stock?.map((v) => (
                  <tr key={v.id}>
                    <td style={td}>{v.product?.name}</td>
                    <td style={td}>{v.sku}</td>
                    <td style={td}>{v.size}</td>
                    <td style={td}>{v.color}</td>
                    <td style={td}>{v.stock}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </>
      )}
    </div>
  );
}

const btnSecondary = { padding: '8px 16px', background: '#fff', color: '#111', border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer' };
const card = { background: '#fff', padding: 20, borderRadius: 10, border: '1px solid #eee' };
const cardLabel = { fontSize: 12, color: '#777', marginBottom: 8 };
const cardValue = { fontSize: 22, fontWeight: 700 };
const sectionCard = { background: '#fff', padding: 20, borderRadius: 10, border: '1px solid #eee', marginBottom: 16 };
const sectionTitle = { fontSize: 14, fontWeight: 700, marginBottom: 12, color: '#777' };
const table = { width: '100%', borderCollapse: 'collapse' };
const th = { textAlign: 'left', padding: '8px 12px', fontSize: 12, color: '#777', borderBottom: '1px solid #eee', fontWeight: 600 };
const td = { padding: '10px 12px', fontSize: 13, borderBottom: '1px solid #f5f5f5' };
const input = { padding: '8px 12px', border: '1px solid #ddd', borderRadius: 6 };
const errorBox = { background: '#fee', color: '#c00', padding: '10px 14px', borderRadius: 6, fontSize: 13, marginBottom: 16 };