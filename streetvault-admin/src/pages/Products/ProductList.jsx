import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import api from '../../api/client';

export default function ProductList() {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(1);

  const fetchProducts = () => {
    setLoading(true);
    api.get('/admin/products', { params: { search, page } })
      .then((res) => setProducts(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  };

  useEffect(() => { fetchProducts(); }, [page]);

  const handleSearch = (e) => {
    e.preventDefault();
    setPage(1);
    fetchProducts();
  };

  const handleDelete = async (product) => {
    if (!confirm(`Hapus produk "${product.name}"?`)) return;
    try {
      await api.delete(`/admin/products/${product.id}`);
      fetchProducts();
    } catch (err) {
      alert(err.response?.data?.message || 'Delete failed');
    }
  };

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
        <h1 style={{ fontSize: 24, fontWeight: 800 }}>Products</h1>
        <Link to="/products/new" style={btnPrimary}>+ Tambah Produk</Link>
      </div>

      <form onSubmit={handleSearch} style={{ marginBottom: 16, display: 'flex', gap: 8 }}>
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Cari nama atau brand..."
          style={{ ...input, maxWidth: 300 }}
        />
        <button type="submit" style={btnSecondary}>Cari</button>
      </form>

      {error && <div style={errorBox}>{error}</div>}

      {loading ? (
        <p>Loading...</p>
      ) : (
        <>
          <table style={table}>
            <thead>
              <tr>
                <th style={th}>ID</th>
                <th style={th}>Nama</th>
                <th style={th}>Kategori</th>
                <th style={th}>Harga</th>
                <th style={th}>Tipe</th>
                <th style={th}>Status</th>
                <th style={th}>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {products.data?.map((p) => (
                <tr key={p.id}>
                  <td style={td}>{p.id}</td>
                  <td style={td}>
                    <div style={{ fontWeight: 600 }}>{p.name}</div>
                    <div style={{ fontSize: 12, color: '#777' }}>{p.brand}</div>
                  </td>
                  <td style={td}>{p.category?.name}</td>
                  <td style={td}>Rp {Number(p.price).toLocaleString('id-ID')}</td>
                  <td style={td}>
                    <span style={{
                      padding: '2px 8px', borderRadius: 4, fontSize: 11,
                      background: p.condition_type === 'THRIFT' ? '#ffefd5' : '#e6f0ff',
                      color: p.condition_type === 'THRIFT' ? '#b86e00' : '#246',
                    }}>
                      {p.condition_type}
                    </span>
                  </td>
                  <td style={td}>
                    <span style={{
                      padding: '2px 8px', borderRadius: 4, fontSize: 11,
                      background: p.is_active ? '#e6f7e6' : '#fee',
                      color: p.is_active ? '#2a7' : '#c00',
                    }}>
                      {p.is_active ? 'Aktif' : 'Nonaktif'}
                    </span>
                  </td>
                  <td style={td}>
                    <Link to={`/products/${p.id}/edit`} style={btnSmall}>Edit</Link>
                    <button onClick={() => handleDelete(p)} style={{ ...btnSmall, color: '#c00' }}>Hapus</button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {products.last_page > 1 && (
            <div style={{ marginTop: 16, display: 'flex', gap: 8, alignItems: 'center' }}>
              <button
                disabled={products.current_page <= 1}
                onClick={() => setPage(products.current_page - 1)}
                style={btnSecondary}
              >
                Sebelumnya
              </button>
              <span style={{ fontSize: 13 }}>
                Halaman {products.current_page} dari {products.last_page}
              </span>
              <button
                disabled={products.current_page >= products.last_page}
                onClick={() => setPage(products.current_page + 1)}
                style={btnSecondary}
              >
                Berikutnya
              </button>
            </div>
          )}
        </>
      )}
    </div>
  );
}

// Styles (sama seperti CategoryList — bisa dipindah ke file shared)
const btnPrimary = {
  padding: '8px 16px', background: '#111', color: '#fff',
  border: 'none', borderRadius: 6, fontWeight: 600,
  cursor: 'pointer', textDecoration: 'none', display: 'inline-block',
};
const btnSecondary = {
  padding: '8px 16px', background: '#fff', color: '#111',
  border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer',
};
const btnSmall = {
  padding: '4px 10px', background: 'transparent', color: '#111',
  border: '1px solid #ddd', borderRadius: 4, fontSize: 12,
  cursor: 'pointer', marginRight: 6, textDecoration: 'none',
  display: 'inline-block',
};
const table = {
  width: '100%', background: '#fff', borderCollapse: 'collapse',
  borderRadius: 8, overflow: 'hidden', border: '1px solid #eee',
};
const th = {
  textAlign: 'left', padding: '12px 16px', fontSize: 12,
  color: '#777', borderBottom: '1px solid #eee', fontWeight: 600,
};
const td = {
  padding: '12px 16px', fontSize: 14, borderBottom: '1px solid #f5f5f5',
};
const input = {
  width: '100%', padding: '8px 12px', border: '1px solid #ddd',
  borderRadius: 6, boxSizing: 'border-box',
};
const errorBox = {
  background: '#fee', color: '#c00', padding: '10px 14px',
  borderRadius: 6, fontSize: 13, marginBottom: 16,
};