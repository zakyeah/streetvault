import { Link, Outlet, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import logo from '../assets/logo-streetvault.png';

const menu = [
  { to: '/', label: 'Dashboard' },
  { to: '/products', label: 'Products' },
  { to: '/categories', label: 'Categories' },
  { to: '/orders', label: 'Orders' },
  { to: '/payments', label: 'Payments' },
  { to: '/customers', label: 'Customers' },
  { to: '/reports', label: 'Reports' },
];

export default function AdminLayout() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = async () => {
    await logout();
    navigate('/login');
  };

  return (
    <div style={{ display: 'flex', minHeight: '100vh', fontFamily: 'Inter, sans-serif' }}>
      <aside style={{
        width: 240, background: '#111111', color: '#fff',
        padding: '24px 16px', display: 'flex', flexDirection: 'column',
      }}>
        <div style={{ marginBottom: 32 }}>
          <img
            src={logo}
            alt="STREETVAULT"
            style={{ height: 28, maxWidth: '100%', display: 'block' }}
          />
        </div>
        <nav style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: 4 }}>
          {menu.map((m) => (
            <Link
              key={m.to}
              to={m.to}
              style={{
                color: '#fff', textDecoration: 'none', padding: '10px 12px',
                borderRadius: 6, fontSize: 14,
              }}
            >
              {m.label}
            </Link>
          ))}
        </nav>
        <div style={{ borderTop: '1px solid #333', paddingTop: 16 }}>
          <div style={{ fontSize: 12, color: '#aaa', marginBottom: 8 }}>
            {user?.name}
          </div>
          <button
            onClick={handleLogout}
            style={{
              width: '100%', padding: '8px 12px', background: '#fff',
              color: '#111', border: 'none', borderRadius: 6, cursor: 'pointer',
              fontWeight: 600,
            }}
          >
            Logout
          </button>
        </div>
      </aside>

      <main style={{ flex: 1, background: '#F5F5F5', padding: 32 }}>
        <Outlet />
      </main>
    </div>
  );
}