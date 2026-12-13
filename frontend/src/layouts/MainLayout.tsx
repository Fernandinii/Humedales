import { useState } from 'react'
import { Outlet, NavLink, useNavigate } from 'react-router-dom'
import {
  Droplets,
  LayoutDashboard,
  History,
  TrendingUp,
  Bell,
  Network,
  Settings,
  Menu,
  X,
  ShieldCheck,
  LogOut,
  UserCircle,
} from 'lucide-react'
import { useAuth } from '../context/AuthContext'
import { ThemeToggle } from '../components/ThemeToggle'

export function MainLayout() {
  const [sidebarOpen, setSidebarOpen] = useState(false)
  const navigate = useNavigate()
  const { user, logout } = useAuth()

  const handleLogout = () => {
    logout()
    navigate('/login', { replace: true })
  }

  const navItems = [
    { to: '/', label: 'Dashboard', icon: LayoutDashboard },
    { to: '/historial', label: 'Historial de Mediciones', icon: History },
    { to: '/predictivo', label: 'Análisis Predictivo', icon: TrendingUp },
    { to: '/alertas', label: 'Alertas', icon: Bell },
    { to: '/estructura', label: 'Humedales y Nodos', icon: Network },
    { to: '/configuracion', label: 'Configuración', icon: Settings },
  ]

  return (
    <div className="flex h-screen flex-col overflow-hidden bg-slate-950 text-slate-100 font-sans md:flex-row">
      {/* Mobile Header */}
      <div className="sticky top-0 z-50 flex shrink-0 items-center justify-between border-b border-line bg-slate-900 px-4 py-3 md:hidden">
        <div className="flex items-center gap-2">
          <div className="rounded-lg bg-cyan-500/10 p-2 text-cyan-400">
            <Droplets className="h-6 w-6" />
          </div>
          <span className="text-lg font-bold text-white">Humedales Web</span>
        </div>
        <div className="flex items-center gap-2">
          <ThemeToggle compact />
          <button
            onClick={() => setSidebarOpen(!sidebarOpen)}
            aria-label="Abrir menú"
            className="rounded-lg border border-line bg-slate-800 p-2 text-slate-300 hover:bg-slate-700 cursor-pointer"
          >
            {sidebarOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
          </button>
        </div>
      </div>

      {/* Mobile overlay */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 z-30 bg-black/60 md:hidden"
          onClick={() => setSidebarOpen(false)}
          aria-hidden="true"
        />
      )}

      {/* Sidebar Navigation */}
      <aside
        className={`fixed inset-y-0 left-0 top-0 z-40 flex h-screen w-64 shrink-0 flex-col border-r border-line bg-slate-900 transition-transform duration-300 ease-in-out md:sticky md:top-0 md:translate-x-0 ${
          sidebarOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="min-h-0 flex-1 overflow-y-auto p-6">
          <div className="mb-8 hidden items-center gap-3 md:flex">
            <div className="rounded-xl border border-cyan-500/20 bg-cyan-500/10 p-2.5 text-cyan-400">
              <Droplets className="h-7 w-7" />
            </div>
            <div>
              <h2 className="text-base font-bold text-white">Humedales Web</h2>
              <p className="text-[11px] text-slate-400">ITVH / Lab Ambiental</p>
            </div>
          </div>

          <ThemeToggle />

          <nav className="mt-4 space-y-1.5">
            {navItems.map((item) => {
              const Icon = item.icon
              return (
                <NavLink
                  key={item.to}
                  to={item.to}
                  end={item.to === '/'}
                  onClick={() => setSidebarOpen(false)}
                  className={({ isActive }) =>
                    `flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium transition-all ${
                      isActive
                        ? 'border border-cyan-500/20 bg-cyan-500/10 text-cyan-400'
                        : 'text-slate-400 hover:bg-slate-800/60 hover:text-slate-200'
                    }`
                  }
                >
                  <Icon className="h-5 w-5 shrink-0" />
                  <span>{item.label}</span>
                </NavLink>
              )
            })}
          </nav>
        </div>

        <div className="shrink-0 space-y-3 border-t border-line p-4">
          <div className="flex items-center gap-3 rounded-xl border border-slate-700/60 bg-slate-800/50 px-3 py-2.5">
            <div className="rounded-lg bg-cyan-500/10 p-1.5 text-cyan-400">
              <UserCircle className="h-5 w-5" />
            </div>
            <div className="min-w-0 text-xs">
              <p className="truncate font-medium text-white">
                {user?.usr_nombre} {user?.usr_apellido ?? ''}
              </p>
              <p className="truncate text-[10px] text-cyan-400">
                {user?.rol_nombre ?? 'Sin rol'}
              </p>
            </div>
          </div>

          <button
            onClick={handleLogout}
            className="flex w-full items-center justify-center gap-2 rounded-xl border border-slate-700 bg-slate-800 px-3 py-2 text-xs font-medium text-slate-300 transition-colors hover:border-rose-500/30 hover:bg-rose-500/10 hover:text-rose-300 cursor-pointer"
          >
            <LogOut className="h-4 w-4" />
            Cerrar sesión
          </button>

          <div className="flex items-center gap-2 px-3 text-[10px] text-slate-500">
            <ShieldCheck className="h-3.5 w-3.5 text-emerald-500" />
            PostgreSQL 18.4 | FastAPI
          </div>
        </div>
      </aside>

      {/* Main Content Area */}
      <main className="min-h-0 flex-1 overflow-y-auto p-6 md:p-10">
        <Outlet />
      </main>
    </div>
  )
}
export default MainLayout
