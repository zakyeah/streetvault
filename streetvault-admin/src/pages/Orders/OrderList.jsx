import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import api from '../../api/client';

export default function OrderList() {
  const [orders, setOrders] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [status, setStatus] = useState('');
  const [page, setPage] = useState(1);

  const fetchOrders = () => {
    setLoading(true);
    api.get('/admin/orders', { params: { order_status: status || undefined, page } })
      .then((res) => setOrders(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  };

  useEffect(() => { fetchOrders(); }, [page, status]);

  const statusColor = (s) => ({
    pending: '#fff3cd', confirmed: '#d1ecf1', processing: '#d4edda',
    shipped: '#cce5ff', completed: '#d4edda', cancelled: '#f8d7da',
  }[s] || '#eee');

  return (
    <div>
      <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 24 }}>Orders</h1>

      <div style={{ display: 'flex', gap: 8, marginBottom: 16 }}>
        <select value={status} onChange={(e) => { setStatus(e.target.value); setPage(1); }} style={input}>
          <option value="">Semua status</option>
          <option value="pending">Pending</option>
          <option value="confirmed">Confirmed</option>
          <option value="processing">Processing</option>
          <option value="shipped">Shipped</option>
          <option value="completed">Completed</option>
          <option value="cancelled">Cancelled</option>
        </select>
      </div>

      {error && <div style={errorBox}>{error}</div>}

      {loading ? <p>Loading...</p> : (
        <>
          <table style={table}>
            <thead>
              <tr>
                <th style={th}>Kode</th>
                <th style={th}>Pelanggan</th>
                <th style={th}>Total</th>
                <th style={th}>Status</th>
                <th style={th}>Pembayaran</th>
                <th style={th}>Tanggal</th>
                <th style={th}>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {orders?.data?.map((o) => (
                <tr key={o.id}>
                  <td style={td}>{o.order_code}</td>
                  <td style={td}>{o.user?.name}</td>
                  <td style={td}>Rp {Number(o.total_amount).toLocaleString('id-ID')}</td>
                  <td style={td}>
                    <span style={{ padding: '2px 8px', borderRadius: 4, fontSize: 11, background: statusColor(o.order_status) }}>
                      {o.order_status}
                    </span>
                  </td>
                  <td style={td}>{o.payment_status}</td>
                  <td style={td}>{new Date(o.created_at).toLocaleDateString('id-ID')}</td>
                  <td style={td}>
                    <Link to={`/orders/${o.id}`} style={btnSmall}>Detail</Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {orders?.last_page > 1 && (
            <div style={{ marginTop: 16, display: 'flex', gap: 8, alignItems: 'center' }}>
              <button disabled={orders.current_page <= 1} onClick={() => setPage(orders.current_page - 1)} style={btnSecondary}>Sebelumnya</button>
              <span style={{ fontSize: 13 }}>Halaman {orders.current_page} dari {orders.last_page}</span>
              <button disabled={orders.current_page >= orders.last_page} onClick={() => setPage(orders.current_page + 1)} style={btnSecondary}>Berikutnya</button>
            </div>
          )}
        </>
      )}
    </div>
  );
}

const btnSecondary = { padding: '8px 16px', background: '#fff', color: '#111', border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer' };
const btnSmall = { padding: '4px 10px', background: 'transparent', color: '#111', border: '1px solid #ddd', borderRadius: 4, fontSize: 12, cursor: 'pointer', textDecoration: 'none', display: 'inline-block' };
const table = { width: '100%', background: '#fff', borderCollapse: 'collapse', borderRadius: 8, overflow: 'hidden', border: '1px solid #eee' };
const th = { textAlign: 'left', padding: '12px 16px', fontSize: 12, color: '#777', borderBottom: '1px solid #eee', fontWeight: 600 };
const td = { padding: '12px 16px', fontSize: 14, borderBottom: '1px solid #f5f5f5' };
const input = { padding: '8px 12px', border: '1px solid #ddd', borderRadius: 6 };
const errorBox = { background: '#fee', color: '#c00', padding: '10px 14px', borderRadius: 6, fontSize: 13, marginBottom: 16 };