import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import ProtectedRoute from './components/ProtectedRoute';
import AdminLayout from './layouts/AdminLayout';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import CategoryList from './pages/Categories/CategoryList';
import ProductList from './pages/Products/ProductList';
import ProductForm from './pages/Products/ProductForm';

// Placeholder — akan diisi di langkah berikutnya
const Placeholder = ({ title }) => (
  <div>
    <h1 style={{ fontSize: 24, fontWeight: 800 }}>{title}</h1>
    <p style={{ color: '#777' }}>Halaman ini akan dibuat di langkah berikutnya.</p>
  </div>
);

export default function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route
            path="/"
            element={
              <ProtectedRoute>
                <AdminLayout />
              </ProtectedRoute>
            }
          >
            <Route index element={<Dashboard />} />
            <Route path="products" element={<ProductList />} />
            <Route path="products/new" element={<ProductForm />} />
            <Route path="products/:id/edit" element={<ProductForm />} />
            <Route path="categories" element={<CategoryList />} />
            <Route path="orders" element={<Placeholder title="Orders" />} />
            <Route path="payments" element={<Placeholder title="Payments" />} />
            <Route path="customers" element={<Placeholder title="Customers" />} />
            <Route path="reports" element={<Placeholder title="Reports" />} />
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}