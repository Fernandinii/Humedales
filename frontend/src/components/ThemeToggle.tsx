import { Moon, Sun } from 'lucide-react'
import { useTheme } from '../context/ThemeContext'

interface ThemeToggleProps {
  compact?: boolean
}

export function ThemeToggle({ compact = false }: ThemeToggleProps) {
  const { isDark, toggleTheme } = useTheme()
  const label = isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro'
  const Icon = isDark ? Sun : Moon

  if (compact) {
    return (
      <button
        type="button"
        onClick={toggleTheme}
        title={label}
        aria-label={label}
        className="rounded-lg border border-line bg-slate-800 p-2 text-slate-300 transition-colors hover:bg-slate-700 hover:text-cyan-400 cursor-pointer"
      >
        <Icon className="h-5 w-5" />
      </button>
    )
  }

  return (
    <button
      type="button"
      onClick={toggleTheme}
      title={label}
      aria-label={label}
      className="flex w-full items-center justify-between gap-2 rounded-xl border border-line bg-slate-800/50 px-3 py-2 text-xs font-medium text-slate-300 transition-colors hover:border-cyan-500/30 hover:text-cyan-400 cursor-pointer"
    >
      <span className="flex items-center gap-2">
        <Icon className="h-4 w-4" />
        {isDark ? 'Modo oscuro' : 'Modo claro'}
      </span>
      <span className="flex h-5 w-9 items-center rounded-full bg-slate-700 p-0.5">
        <span
          className={`h-4 w-4 rounded-full bg-[#f8fafc] shadow transition-transform duration-300 ${
            isDark ? 'translate-x-0' : 'translate-x-4'
          }`}
        />
      </span>
    </button>
  )
}
