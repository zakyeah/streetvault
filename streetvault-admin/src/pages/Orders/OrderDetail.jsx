import { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import api from '../../api/client';

export default function OrderDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [order, setOrder] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [newStatus, setNewStatus] = useState('');
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    api.get(`/admin/orders/${id}`)
      .then((res) => {
        setOrder(res.data.data);
        setNewStatus(res.data.data.order_status);
      })
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  }, [id]);

  const updateStatus = async () => {
    setSaving(true);
    try {
      const res = await api.patch(`/admin/orders/${id}/status`, { order_status: newStatus });
      setOrder(res.data.data);
    } catch (err) {
      alert(err.response?.data?.message || 'Update failed');
    } finally {
      setSaving(false);
    }
  };

  if (loading) return <p>Loading...</p>;
  if (error) return <p style={{ color: 'red' }}>{error}</p>;
  if (!order) return null;

  return (
    <div>
      <button onClick={() => navigate('/orders')} style={btnSecondary}>← Kembali</button>
      <h1 style={{ fontSize: 24, fontWeight: 800, margin: '16px 0' }}>Order {order.order_code}</h1>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16, marginBottom: 24 }}>
        <div style={card}>
          <h3 style={cardTitle}>Pelanggan</h3>
          <p>{order.user?.name}</p>
          <p style={{ color: '#777', fontSize: 13 }}>{order.user?.email}</p>
          <p style={{ marginTop: 12 }}><strong>Penerima:</strong> {order.recipient_name}</p>
          <p><strong>Telepon:</strong> {order.recipient_phone}</p>
          <p><strong>Alamat:</strong> {order.shipping_address}</p>
          <p>{order.shipping_city}, {order.shipping_province} {order.shipping_postal_code}</p>
        </div>

        <div style={card}>
          <h3 style={cardTitle}>Status</h3>
          <p><strong>Order:</strong> {order.order_status}</p>
          <p><strong>Pembayaran:</strong> {order.payment_status}</p>
          <p><strong>Catatan:</strong> {order.notes || '-'}</p>
          <div style={{ marginTop: 12, display: 'flex', gap: 8 }}>
            <select value={newStatus} onChange={(e) => setNewStatus(e.target.value)} style={input}>
              <option value="pending">Pending</option>
              <option value="confirmed">Confirmed</option>
              <option value="processing">Processing</option>
              <option value="shipped">Shipped</option>
              <option value="completed">Completed</option>
              <option value="cancelled">Cancelled</option>
            </select>
            <button onClick={updateStatus} disabled={saving} style={btnPrimary}>
              {saving ? 'Menyimpan...' : 'Ubah Status'}
            </button>
          </div>
        </div>
      </div>

      <div style={card}>
        <h3 style={cardTitle}>Item</h3>
        <table style={table}>
          <thead>
            <tr>
              <th style={th}>Produk</th>
              <th style={th}>Varian</th>
              <th style={th}>Harga</th>
              <th style={th}>Qty</th>
              <th style={th}>Subtotal</th>
            </tr>
          </thead>
          <tbody>
            {order.items?.map((it) => (
              <tr key={it.id}>
                <td style={td}>
                  {it.product_name}
                  <span style={{ marginLeft: 8, fontSize: 11, padding: '2px 6px', background: it.product_condition === 'THRIFT' ? '#ffefd5' : '#e6f0ff', borderRadius: 4 }}>
                    {it.product_condition}
                  </span>
                </td>
                <td style={td}>{it.product_size} / {it.product_color}</td>
                <td style={td}>Rp {Number(it.unit_price).toLocaleString('id-ID')}</td>
                <td style={td}>{it.quantity}</td>
                <td style={td}>Rp {Number(it.subtotal).toLocaleString('id-ID')}</td>
              </tr>
            ))}
          </tbody>
        </table>
        <div style={{ marginTop: 16, textAlign: 'right' }}>
          <p>Subtotal: Rp {Number(order.subtotal).toLocaleString('id-ID')}</p>
          <p>Ongkir: Rp {Number(order.shipping_cost).toLocaleString('id-ID')}</p>
          <p style={{ fontWeight: 700, fontSize: 18 }}>Total: Rp {Number(order.total_amount).toLocaleString('id-ID')}</p>
        </div>
      </div>

      {order.payments?.length > 0 && (
        <div style={{ ...card, marginTop: 16 }}>
          <h3 style={cardTitle}>Pembayaran</h3>
          {order.payments.map((p) => (
            <div key={p.id} style={{ marginBottom: 12 }}>
              <p><strong>Metode:</strong> {p.payment_method}</p>
              <p><strong>Jumlah:</strong> Rp {Number(p.payment_amount).toLocaleString('id-ID')}</p>
              <p><strong>Status:</strong> {p.verification_status}</p>
              {p.payment_proof && (
                <img src={`http://localhost:8000/storage/${p.payment_proof}`} alt="Bukti" style={{ maxWidth: 200, borderRadius: 6, marginTop: 8 }} />
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

const btnPrimary = { padding: '8px 16px', background: '#111', color: '#fff', border: 'none', borderRadius: 6, fontWeight: 600, cursor: 'pointer' };
const btnSecondary = { padding: '8px 16px', background: '#fff', color: '#111', border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer' };
const card = { background: '#fff', padding: 20, borderRadius: 10, border: '1px solid #eee' };
const cardTitle = { fontSize: 14, fontWeight: 700, marginBottom: 12, color: '#777' };
const table = { width: '100%', borderCollapse: 'collapse' };
const th = { textAlign: 'left', padding: '8px 12px', fontSize: 12, color: '#777', borderBottom: '1px solid #eee', fontWeight: 600 };
const td = { padding: '10px 12px', fontSize: 13, borderBottom: '1px solid #f5f5f5' };
const input = { padding: '8px 12px', border: '1px solid #ddd', borderRadius: 6 };