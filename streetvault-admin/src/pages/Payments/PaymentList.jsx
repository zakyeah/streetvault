import { useEffect, useState } from 'react';
import api from '../../api/client';

export default function PaymentList() {
  const [payments, setPayments] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [status, setStatus] = useState('pending');
  const [page, setPage] = useState(1);

  const fetchPayments = () => {
    setLoading(true);
    api.get('/admin/payments', { params: { verification_status: status || undefined, page } })
      .then((res) => setPayments(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  };

  useEffect(() => { fetchPayments(); }, [status, page]);

  const verify = async (id) => {
    if (!confirm('Verifikasi pembayaran ini?')) return;
    try {
      await api.patch(`/admin/payments/${id}/verify`);
      fetchPayments();
    } catch (err) {
      alert(err.response?.data?.message || 'Verify failed');
    }
  };

  const reject = async (id) => {
    const note = prompt('Alasan penolakan:');
    if (note === null) return;
    try {
      await api.patch(`/admin/payments/${id}/reject`, { admin_note: note });
      fetchPayments();
    } catch (err) {
      alert(err.response?.data?.message || 'Reject failed');
    }
  };

  return (
    <div>
      <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 24 }}>Payments</h1>

      <select value={status} onChange={(e) => { setStatus(e.target.value); setPage(1); }} style={input}>
        <option value="">Semua</option>
        <option value="pending">Pending</option>
        <option value="verified">Verified</option>
        <option value="rejected">Rejected</option>
      </select>

      {error && <div style={errorBox}>{error}</div>}

      {loading ? <p>Loading...</p> : (
        <table style={{ ...table, marginTop: 16 }}>
          <thead>
            <tr>
              <th style={th}>Order</th>
              <th style={th}>Metode</th>
              <th style={th}>Jumlah</th>
              <th style={th}>Bukti</th>
              <th style={th}>Status</th>
              <th style={th}>Aksi</th>
            </tr>
          </thead>
          <tbody>
            {payments?.data?.map((p) => (
              <tr key={p.id}>
                <td style={td}>{p.order?.order_code}</td>
                <td style={td}>{p.payment_method}</td>
                <td style={td}>Rp {Number(p.payment_amount).toLocaleString('id-ID')}</td>
                <td style={td}>
                  {p.payment_proof ? (
                    <a href={`http://localhost:8000/storage/${p.payment_proof}`} target="_blank" rel="noreferrer">Lihat</a>
                  ) : '-'}
                </td>
                <td style={td}>{p.verification_status}</td>
                <td style={td}>
                  {p.verification_status === 'pending' && (
                    <>
                      <button onClick={() => verify(p.id)} style={{ ...btnSmall, color: '#2a7' }}>Verifikasi</button>
                      <button onClick={() => reject(p.id)} style={{ ...btnSmall, color: '#c00' }}>Tolak</button>
                    </>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
}

const btnSmall = { padding: '4px 10px', background: 'transparent', color: '#111', border: '1px solid #ddd', borderRadius: 4, fontSize: 12, cursor: 'pointer', marginRight: 6 };
const table = { width: '100%', background: '#fff', borderCollapse: 'collapse', borderRadius: 8, overflow: 'hidden', border: '1px solid #eee' };
const th = { textAlign: 'left', padding: '12px 16px', fontSize: 12, color: '#777', borderBottom: '1px solid #eee', fontWeight: 600 };
const td = { padding: '12px 16px', fontSize: 14, borderBottom: '1px solid #f5f5f5' };
const input = { padding: '8px 12px', border: '1px solid #ddd', borderRadius: 6 };
const errorBox = { background: '#fee', color: '#c00', padding: '10px 14px', borderRadius: 6, fontSize: 13, marginBottom: 16 };