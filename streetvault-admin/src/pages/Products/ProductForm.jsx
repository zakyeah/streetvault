import { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import api from '../../api/client';

export default function ProductForm() {
  const { id } = useParams();
  const navigate = useNavigate();
  const isEdit = !!id;

  const [categories, setCategories] = useState([]);
  const [form, setForm] = useState({
    category_id: '',
    name: '',
    slug: '',
    brand: '',
    description: '',
    price: '',
    condition_type: 'NEW',
    condition_grade: '',
    condition_note: '',
    is_featured: false,
    is_active: true,
  });
  const [variants, setVariants] = useState([]);
  const [images, setImages] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    api.get('/admin/categories').then((res) => setCategories(res.data.data));
    if (isEdit) {
      api.get(`/admin/products/${id}`).then((res) => {
        const p = res.data.data;
        setForm({
          category_id: p.category_id,
          name: p.name,
          slug: p.slug,
          brand: p.brand || '',
          description: p.description || '',
          price: p.price,
          condition_type: p.condition_type,
          condition_grade: p.condition_grade || '',
          condition_note: p.condition_note || '',
          is_featured: !!p.is_featured,
          is_active: !!p.is_active,
        });
        setVariants(p.variants || []);
        setImages(p.images || []);
      }).finally(() => setLoading(false));
    } else {
      setLoading(false);
    }
  }, [id, isEdit]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      if (isEdit) {
        await api.put(`/admin/products/${id}`, form);
        navigate('/products');
      } else {
        const res = await api.post('/admin/products', form);
        navigate(`/products/${res.data.data.id}/edit`);
      }
    } catch (err) {
      setError(err.response?.data?.message || 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  if (loading) return <p>Loading...</p>;

  return (
    <div>
      <h1 style={{ fontSize: 24, fontWeight: 800, marginBottom: 24 }}>
        {isEdit ? 'Edit Produk' : 'Tambah Produk'}
      </h1>

      {error && <div style={errorBox}>{error}</div>}

      <form onSubmit={handleSubmit} style={{ background: '#fff', padding: 24, borderRadius: 10, maxWidth: 700 }}>
        <label style={label}>Kategori</label>
        <select
          style={input}
          value={form.category_id}
          onChange={(e) => setForm({ ...form, category_id: e.target.value })}
          required
        >
          <option value="">Pilih kategori</option>
          {categories.map((c) => (
            <option key={c.id} value={c.id}>{c.name}</option>
          ))}
        </select>

        <label style={label}>Nama Produk</label>
        <input style={input} value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} required />

        <label style={label}>Slug (opsional)</label>
        <input style={input} value={form.slug} onChange={(e) => setForm({ ...form, slug: e.target.value })} />

        <label style={label}>Brand</label>
        <input style={input} value={form.brand} onChange={(e) => setForm({ ...form, brand: e.target.value })} />

        <label style={label}>Deskripsi</label>
        <textarea
          style={{ ...input, minHeight: 80 }}
          value={form.description}
          onChange={(e) => setForm({ ...form, description: e.target.value })}
        />

        <label style={label}>Harga (Rp)</label>
        <input
          type="number" style={input}
          value={form.price}
          onChange={(e) => setForm({ ...form, price: e.target.value })}
          required
        />

        <label style={label}>Tipe</label>
        <select
          style={input}
          value={form.condition_type}
          onChange={(e) => setForm({ ...form, condition_type: e.target.value })}
        >
          <option value="NEW">NEW</option>
          <option value="THRIFT">THRIFT</option>
        </select>

        {form.condition_type === 'THRIFT' && (
          <>
            <label style={label}>Grade Kondisi (mis. 8/10)</label>
            <input
              style={input}
              value={form.condition_grade}
              onChange={(e) => setForm({ ...form, condition_grade: e.target.value })}
            />
            <label style={label}>Catatan Kondisi</label>
            <textarea
              style={{ ...input, minHeight: 60 }}
              value={form.condition_note}
              onChange={(e) => setForm({ ...form, condition_note: e.target.value })}
            />
          </>
        )}

        <label style={{ ...label, display: 'flex', alignItems: 'center', gap: 8 }}>
          <input
            type="checkbox"
            checked={form.is_featured}
            onChange={(e) => setForm({ ...form, is_featured: e.target.checked })}
          />
          Featured
        </label>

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
          <button type="button" onClick={() => navigate('/products')} style={btnSecondary}>
            Batal
          </button>
        </div>
      </form>

      {isEdit && (
        <>
          <VariantManager productId={id} variants={variants} onChange={setVariants} />
          <ImageManager productId={id} images={images} onChange={setImages} />
        </>
      )}
    </div>
  );
}

// ===== Variant Manager =====
function VariantManager({ productId, variants, onChange }) {
  const [form, setForm] = useState({ sku: '', size: '', color: '', stock: 0 });
  const [adding, setAdding] = useState(false);

  const add = async (e) => {
    e.preventDefault();
    setAdding(true);
    try {
      const res = await api.post(`/admin/products/${productId}/variants`, form);
      onChange([...variants, res.data.data]);
      setForm({ sku: '', size: '', color: '', stock: 0 });
    } catch (err) {
      alert(err.response?.data?.message || 'Gagal tambah varian');
    } finally {
      setAdding(false);
    }
  };

  const updateStock = async (v, stock) => {
    try {
      const res = await api.put(`/admin/products/${productId}/variants/${v.id}`, { ...v, stock: Number(stock) });
      onChange(variants.map((x) => x.id === v.id ? res.data.data : x));
    } catch (err) {
      alert(err.response?.data?.message || 'Gagal update stok');
    }
  };

  const remove = async (v) => {
    if (!confirm(`Hapus varian ${v.sku}?`)) return;
    try {
      await api.delete(`/admin/products/${productId}/variants/${v.id}`);
      onChange(variants.filter((x) => x.id !== v.id));
    } catch (err) {
      alert(err.response?.data?.message || 'Gagal hapus varian');
    }
  };

  return (
    <div style={{ background: '#fff', padding: 24, borderRadius: 10, maxWidth: 700, marginTop: 24 }}>
      <h2 style={{ fontSize: 16, fontWeight: 700, marginBottom: 16 }}>Varian</h2>
      <table style={table}>
        <thead>
          <tr>
            <th style={th}>SKU</th>
            <th style={th}>Ukuran</th>
            <th style={th}>Warna</th>
            <th style={th}>Stok</th>
            <th style={th}>Aksi</th>
          </tr>
        </thead>
        <tbody>
          {variants.map((v) => (
            <tr key={v.id}>
              <td style={td}>{v.sku}</td>
              <td style={td}>{v.size || '-'}</td>
              <td style={td}>{v.color || '-'}</td>
              <td style={td}>
                <input
                  type="number"
                  defaultValue={v.stock}
                  onBlur={(e) => updateStock(v, e.target.value)}
                  style={{ ...input, width: 80 }}
                />
              </td>
              <td style={td}>
                <button onClick={() => remove(v)} style={{ ...btnSmall, color: '#c00' }}>Hapus</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      <form onSubmit={add} style={{ display: 'grid', gridTemplateColumns: '2fr 1fr 1fr 1fr auto', gap: 8, marginTop: 12 }}>
        <input style={input} placeholder="SKU" value={form.sku} onChange={(e) => setForm({ ...form, sku: e.target.value })} required />
        <input style={input} placeholder="Size" value={form.size} onChange={(e) => setForm({ ...form, size: e.target.value })} />
        <input style={input} placeholder="Color" value={form.color} onChange={(e) => setForm({ ...form, color: e.target.value })} />
        <input type="number" style={input} placeholder="Stock" value={form.stock} onChange={(e) => setForm({ ...form, stock: e.target.value })} required />
        <button type="submit" disabled={adding} style={btnPrimary}>+</button>
      </form>
    </div>
  );
}

// ===== Image Manager =====
function ImageManager({ productId, images, onChange }) {
  const [uploading, setUploading] = useState(false);

  const upload = async (e) => {
    const file = e.target.files[0];
    if (!file) return;
    setUploading(true);
    const fd = new FormData();
    fd.append('image', file);
    fd.append('is_primary', images.length === 0 ? '1' : '0');
    try {
      const res = await api.post(`/admin/products/${productId}/images`, fd, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      onChange([...images, res.data.data]);
    } catch (err) {
      alert(err.response?.data?.message || 'Upload gagal');
    } finally {
      setUploading(false);
      e.target.value = '';
    }
  };

  const remove = async (img) => {
    if (!confirm('Hapus gambar?')) return;
    try {
      await api.delete(`/admin/products/${productId}/images/${img.id}`);
      onChange(images.filter((x) => x.id !== img.id));
    } catch (err) {
      alert(err.response?.data?.message || 'Gagal hapus');
    }
  };

  return (
    <div style={{ background: '#fff', padding: 24, borderRadius: 10, maxWidth: 700, marginTop: 24 }}>
      <h2 style={{ fontSize: 16, fontWeight: 700, marginBottom: 16 }}>Gambar</h2>
      <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', marginBottom: 16 }}>
        {images.map((img) => (
          <div key={img.id} style={{ position: 'relative' }}>
            <img
              src={`http://localhost:8000/storage/${img.image_path}`}
              alt=""
              style={{ width: 100, height: 100, objectFit: 'cover', borderRadius: 6, border: '1px solid #eee' }}
            />
            {img.is_primary && (
              <span style={{
                position: 'absolute', top: 4, left: 4, background: '#111', color: '#fff',
                fontSize: 10, padding: '2px 6px', borderRadius: 4,
              }}>Utama</span>
            )}
            <button
              onClick={() => remove(img)}
              style={{
                position: 'absolute', top: 4, right: 4, background: '#c00',
                color: '#fff', border: 'none', borderRadius: '50%', width: 22, height: 22,
                cursor: 'pointer', fontSize: 12,
              }}
            >×</button>
          </div>
        ))}
      </div>
      <input type="file" accept="image/*" onChange={upload} disabled={uploading} />
      {uploading && <span style={{ fontSize: 12, marginLeft: 8 }}>Uploading...</span>}
    </div>
  );
}

// Styles (sama seperti sebelumnya)
const btnPrimary = { padding: '8px 16px', background: '#111', color: '#fff', border: 'none', borderRadius: 6, fontWeight: 600, cursor: 'pointer' };
const btnSecondary = { padding: '8px 16px', background: '#fff', color: '#111', border: '1px solid #ddd', borderRadius: 6, cursor: 'pointer' };
const btnSmall = { padding: '4px 10px', background: 'transparent', color: '#111', border: '1px solid #ddd', borderRadius: 4, fontSize: 12, cursor: 'pointer' };
const table = { width: '100%', background: '#fff', borderCollapse: 'collapse', border: '1px solid #eee' };
const th = { textAlign: 'left', padding: '10px 12px', fontSize: 12, color: '#777', borderBottom: '1px solid #eee', fontWeight: 600 };
const td = { padding: '10px 12px', fontSize: 14, borderBottom: '1px solid #f5f5f5' };
const label = { display: 'block', fontSize: 13, marginBottom: 4, marginTop: 12 };
const input = { width: '100%', padding: '8px 12px', border: '1px solid #ddd', borderRadius: 6, boxSizing: 'border-box' };
const errorBox = { background: '#fee', color: '#c00', padding: '10px 14px', borderRadius: 6, fontSize: 13, marginBottom: 16 };