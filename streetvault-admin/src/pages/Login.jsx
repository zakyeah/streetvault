import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import logo from '../assets/logo-streetvault.png';

export default function Login() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const [email, setEmail] = useState('admin@streetvault.test');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      await login(email, password);
      navigate('/');
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Login failed');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{
      minHeight: '100vh', display: 'flex', alignItems: 'center',
      justifyContent: 'center', background: '#111111', fontFamily: 'Inter, sans-serif',
    }}>
      <form onSubmit={handleSubmit} style={{
        background: '#fff', padding: 32, borderRadius: 12, width: 360,
      }}>
        <img
          src={logo}
          alt="STREETVAULT"
          style={{ height: 40, marginBottom: 4, display: 'block' }}
        />
        <p style={{ color: '#777', fontSize: 13, marginBottom: 24 }}>Admin Dashboard</p>

        {error && (
          <div style={{
            background: '#fee', color: '#c00', padding: '8px 12px',
            borderRadius: 6, fontSize: 13, marginBottom: 16,
          }}>
            {error}
          </div>
        )}

        <label style={{ display: 'block', fontSize: 13, marginBottom: 4 }}>Email</label>
        <input
          type="email" value={email} onChange={(e) => setEmail(e.target.value)}
          required
          style={{
            width: '100%', padding: '10px 12px', border: '1px solid #ddd',
            borderRadius: 6, marginBottom: 16, boxSizing: 'border-box',
          }}
        />

        <label style={{ display: 'block', fontSize: 13, marginBottom: 4 }}>Password</label>
        <input
          type="password" value={password} onChange={(e) => setPassword(e.target.value)}
          required
          style={{
            width: '100%', padding: '10px 12px', border: '1px solid #ddd',
            borderRadius: 6, marginBottom: 20, boxSizing: 'border-box',
          }}
        />

        <button
          type="submit" disabled={loading}
          style={{
            width: '100%', padding: '10px 12px', background: '#111', color: '#fff',
            border: 'none', borderRadius: 6, fontWeight: 600, cursor: 'pointer',
          }}
        >
          {loading ? 'Loading...' : 'Login'}
        </button>
      </form>
    </div>
  );
}