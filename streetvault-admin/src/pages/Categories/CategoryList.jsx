import { useEffect, useState } from 'react';
import api from '../../api/client';

export default function CategoryList() {
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [showForm, setShowForm] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState({ name: '', slug: '', image: '', is_active: true });
  const [saving, setSaving] = useState(false);

  const fetchCategories = () => {
    setLoading(true);
    api.get('/admin/categories')
      .then((res) => setCategories(res.data.data))
      .catch((err) => setError(err.response?.data?.message || 'Failed to load'))
      .finally(() => setLoading(false));
  };

  useEffect(() => { fetchCategories(); }, []);

  const openCreate = () => {
    setEditing(null);
    setForm({ name: '', slug: '', image: '', is_active: true });
    setShowForm(true);
  };

  const openEdit = (cat) => {
    setEditing(cat);
    setForm({
      name: cat.name,
      slug: cat.slug,
      image: cat.image || '',
      is_active: !!cat.is_active,
    });
    setShowForm(true);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      if (editing) {
        await api.put(`/admin/categories/${editing.id}`, form);
      } else {
        await api.post('/admin/categories', form);
      }
      setShowForm(false);
      fetchCategories();
    } catch (err) {
      setError(err.response?.data?.message || 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (cat) => {
    if (!confirm(`Hapus kategori "${cat.name}"?`)) return;
    try {
      await api.delete(`/admin/categories/${cat.id}`);
      fetchCategories();
    } catch (err) {
      alert(err.response?.data?.message || 'Delete failed');
    }
  };

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
        <h1 style={{ fontSize: 24, fontWeight: 800 }}>Categories</h1>
        <button onClick={openCreate} style={btnPrimary}>+ Tambah Kategori</button>
      </div>

      {error && <div style={errorBox}>{error}</div>}

      {loading ? (
        <p>Loading...</p>
      ) : (
        <table style={table}>
          <thead>
            <tr>
              <th style={th}>ID</th>
              <th style={th}>Nama</th>
              <th style={th}>Slug</th>
              <th style={th}>Status</th>
              <th style={th}>Aksi</th>
            </tr>
          </thead>
          <tbody>
            {categories.map((cat) => (
              <tr key={cat.id}>
                <td style={td}>{cat.id}</td>
                <td style={td}>{cat.name}</td>
                <td style={td}>{cat.slug}</td>
                <td style={td}>
                  <span style={{
                    padding: '2px 8px', borderRadius: 4, fontSize: 12,
                    background: cat.is_active ? '#e6f7e6' : '#fee',
                    color: cat.is_active ? '#2a7' : '#c00',
                  }}>
                    {cat.is_active ? 'Aktif' : 'Nonaktif'}
                  </span>
                </td>
                <td style={td}>
                  <button onClick={() => openEdit(cat)} style={btnSmall}>Edit</button>
                  <button onClick={() => handleDelete(cat)} style={{ ...btnSmall, color: '#c00' }}>Hapus</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}

      {showForm && (
        <div style={modalOverlay}>
          <div style={modal}>
            <h2 style={{ fontSize: 18, fontWeight: 700, marginBottom: 16 }}>
              {editing ? 'Edit Kategori' : 'Tambah Kategori'}
            </h2>
            <form onSubmit={handleSubmit}>
              <label style={label}>Nama</label>
              <input
                style={input}
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                required
              />

              <label style={label}>Slug (opsional)</label>
              <input
                style={input}
                value={form.slug}
                onChange={(e) => setForm({ ...form, slug: e.target.value })}
                placeholder="otomatis dari nama jika kosong"
              />

              <label style={label}>Image URL (opsional)</label>
              <input
                style={input}
                value={form.image}
                onChange={(e) => setForm({ ...form, image: e.target.value })}
              />

              <label style={{ ...label, display: 'flex', alignItems: 'center', gap: 8 }}>
                <input
                  type="checkbox"
                  checked={form.is_active}
                  onChange={(e) => setForm({ ...form, is_active: e.target.checked })}
                />
                Aktif
              </label>

              <div style={{ display: 'flex', gap: 8, marginTop: 20 }}>
                <button type="submit" disabled={saving} style={btnPrimary}>
                  {saving ? 'Menyimpan...' : 'Simpan'}
                </button>
                <button type="button" onClick={() => setShowForm(false)} style={btnSecondary}>
                  Batal
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}

// ===== Styles =====
const btnPrimary = {
  padding: '8px 16px', background: '#111', color: '#fff',
  border: 'none', borderRadius: 6, fontWeight: 600, cursor: 'pointer',
};
const btnSecondary = {
  padding: '8px 16px', background: '#fff', color: '#111',
  border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer',
};
const btnSmall = {
  padding: '4px 10px', background: 'transparent', color: '#111',
  border: '1px solid #ddd', borderRadius: 4, fontSize: 12,
  cursor: 'pointer', marginRight: 6,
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
const label = {
  display: 'block', fontSize: 13, marginBottom: 4, marginTop: 12,
};
const input = {
  width: '100%', padding: '8px 12px', border: '1px solid #ddd',
  borderRadius: 6, boxSizing: 'border-box',
};
const modalOverlay = {
  position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.5)',
  display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 100,
};
const modal = {
  background: '#fff', padding: 24, borderRadius: 10, width: 400,
  maxHeight: '90vh', overflowY: 'auto',
};
const errorBox = {
  background: '#fee', color: '#c00', padding: '10px 14px',
  borderRadius: 6, fontSize: 13, marginBottom: 16,
};