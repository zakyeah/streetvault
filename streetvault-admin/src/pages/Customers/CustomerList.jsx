import { useEffect, useState } from 'react';
import api from '../../api/client';

export default function CustomerList() {
  const [customers, setCustomers] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(1);
  const [selected, setSelected] = useState(null);

  const fetchCustomers = () => {
    setLoading(true);
    api.get('/admin/customers', { params: { search, page } })
      .then((res) => setCustomers(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  };

  useEffect(() => { fetchCustomers(); }, [page]);

  const openDetail = async (id) => {
    try {
      const res = await api.get(`/admin/customers/${id}`);
      setSelected(res.data.data);
    } catch (err) {
      alert(err.response?.data?.message || 'Failed to load detail');
    }
  };

  return (
    <div>
      <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 24 }}>Customers</h1>

      <form onSubmit={(e) => { e.preventDefault(); setPage(1); fetchCustomers(); }} style={{ marginBottom: 16, display: 'flex', gap: 8 }}>
        <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Cari nama atau email..." style={{ ...input, maxWidth: 300 }} />
        <button type="submit" style={btnSecondary}>Cari</button>
      </form>

      {error && <div style={errorBox}>{error}</div>}

      {loading ? <p>Loading...</p> : (
        <table style={table}>
          <thead>
            <tr>
              <th style={th}>ID</th>
              <th style={th}>Nama</th>
              <th style={th}>Email</th>
              <th style={th}>Telepon</th>
              <th style={th}>Aksi</th>
            </tr>
          </thead>
          <tbody>
            {customers?.data?.map((c) => (
              <tr key={c.id}>
                <td style={td}>{c.id}</td>
                <td style={td}>{c.name}</td>
                <td style={td}>{c.email}</td>
                <td style={td}>{c.phone || '-'}</td>
                <td style={td}>
                  <button onClick={() => openDetail(c.id)} style={btnSmall}>Detail</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}

      {selected && (
        <div style={modalOverlay}>
          <div style={modal}>
            <h2 style={{ fontSize: 18, fontWeight: 700, marginBottom: 16 }}>{selected.name}</h2>
            <p style={{ fontSize: 13, color: '#777' }}>{selected.email}</p>
            <p style={{ fontSize: 13, color: '#777' }}>{selected.phone || '-'}</p>

            <h3 style={{ fontSize: 14, fontWeight: 700, marginTop: 16, marginBottom: 8 }}>Alamat</h3>
            {selected.addresses?.length ? selected.addresses.map((a) => (
              <div key={a.id} style={{ fontSize: 13, marginBottom: 8 }}>
                {a.recipient_name} — {a.full_address}, {a.city}, {a.province} {a.postal_code}
                {a.is_default && <span style={{ marginLeft: 8, fontSize: 11, color: '#2a7' }}>Utama</span>}
              </div>
            )) : <p style={{ fontSize: 13, color: '#777' }}>Belum ada alamat</p>}

            <h3 style={{ fontSize: 14, fontWeight: 700, marginTop: 16, marginBottom: 8 }}>Riwayat Transaksi</h3>
            {selected.orders?.length ? selected.orders.map((o) => (
              <div key={o.id} style={{ fontSize: 13, marginBottom: 4 }}>
                {o.order_code} — Rp {Number(o.total_amount).toLocaleString('id-ID')} — {o.order_status}
              </div>
            )) : <p style={{ fontSize: 13, color: '#777' }}>Belum ada transaksi</p>}

            <button onClick={() => setSelected(null)} style={{ ...btnSecondary, marginTop: 16 }}>Tutup</button>
          </div>
        </div>
      )}
    </div>
  );
}

const btnSecondary = { padding: '8px 16px', background: '#fff', color: '#111', border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer' };
const btnSmall = { padding: '4px 10px', background: 'transparent', color: '#111', border: '1px solid #ddd', borderRadius: 4, fontSize: 12, cursor: 'pointer' };
const table = { width: '100%', background: '#fff', borderCollapse: 'collapse', borderRadius: 8, overflow: 'hidden', border: '1px solid #eee' };
const th = { textAlign: 'left', padding: '12px 16px', fontSize: 12, color: '#777', borderBottom: '1px solid #eee', fontWeight: 600 };
const td = { padding: '12px 16px', fontSize: 14, borderBottom: '1px solid #f5f5f5' };
const input = { padding: '8px 12px', border: '1px solid #ddd', borderRadius: 6 };
const errorBox = { background: '#fee', color: '#c00', padding: '10px 14px', borderRadius: 6, fontSize: 13, marginBottom: 16 };
const modalOverlay = { position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.5)', display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 100 };
const modal = { background: '#fff', padding: 24, borderRadius: 10, width: 480, maxHeight: '90vh', overflowY: 'auto' };