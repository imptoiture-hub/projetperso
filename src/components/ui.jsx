import { useEffect } from 'react'

// Conteneur blanc arrondi, base de la plupart des panneaux.
export function Card({ className = '', children, ...rest }) {
  return (
    <div
      className={`rounded-2xl border border-blush-100 bg-white/80 shadow-card backdrop-blur-sm ${className}`}
      {...rest}
    >
      {children}
    </div>
  )
}

// En-tête de page : surtitre, titre serif et zone d'actions.
export function PageHeader({ eyebrow, title, subtitle, children }) {
  return (
    <div className="mb-6 flex flex-wrap items-end justify-between gap-4">
      <div>
        {eyebrow && (
          <p className="mb-1 text-xs font-semibold uppercase tracking-[0.2em] text-blush-500">
            {eyebrow}
          </p>
        )}
        <h1 className="font-display text-3xl font-semibold leading-tight text-ink sm:text-4xl">
          {title}
        </h1>
        {subtitle && <p className="mt-1 text-sm text-ink/55">{subtitle}</p>}
      </div>
      {children && <div className="flex flex-wrap items-center gap-2">{children}</div>}
    </div>
  )
}

const TONES = {
  ok: 'bg-sage-100 text-sage-700 ring-sage-200',
  no: 'bg-blush-100 text-blush-700 ring-blush-200',
  warn: 'bg-gold-100 text-gold-700 ring-gold-200',
  info: 'bg-blue-50 text-blue-700 ring-blue-200',
  neutral: 'bg-ink/5 text-ink/60 ring-ink/10',
}

export function Badge({ tone = 'neutral', children, className = '' }) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-medium ring-1 ring-inset ${TONES[tone]} ${className}`}
    >
      {children}
    </span>
  )
}

// Barre de progression simple (rose), avec valeur sur un maximum.
export function ProgressBar({ value, max = 100, tone = 'blush', className = '' }) {
  const pct = max > 0 ? Math.min(100, Math.round((value / max) * 100)) : 0
  const bar = tone === 'sage' ? 'bg-sage-400' : tone === 'gold' ? 'bg-gold-400' : 'bg-blush-400'
  return (
    <div className={`h-2.5 w-full overflow-hidden rounded-full bg-ink/8 ${className}`}>
      <div
        className={`h-full rounded-full ${bar} transition-all duration-500`}
        style={{ width: `${pct}%` }}
      />
    </div>
  )
}

export function Button({ variant = 'primary', className = '', type = 'button', ...rest }) {
  const styles = {
    primary: 'bg-blush-500 text-white hover:bg-blush-600 shadow-sm',
    ghost: 'bg-white/70 text-ink/70 ring-1 ring-inset ring-blush-200 hover:bg-white',
    sage: 'bg-sage-500 text-white hover:bg-sage-600 shadow-sm',
    subtle: 'bg-blush-50 text-blush-700 hover:bg-blush-100',
    danger: 'bg-white text-blush-600 ring-1 ring-inset ring-blush-200 hover:bg-blush-50',
  }
  return (
    <button
      type={type}
      className={`inline-flex items-center justify-center gap-1.5 rounded-xl px-4 py-2 text-sm font-medium transition disabled:cursor-not-allowed disabled:opacity-50 ${styles[variant]} ${className}`}
      {...rest}
    />
  )
}

export function EmptyState({ icon = '✨', title, hint, action }) {
  return (
    <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-blush-200 bg-white/50 px-6 py-12 text-center">
      <div className="mb-3 text-3xl">{icon}</div>
      <p className="font-display text-xl text-ink">{title}</p>
      {hint && <p className="mt-1 max-w-sm text-sm text-ink/50">{hint}</p>}
      {action && <div className="mt-4">{action}</div>}
    </div>
  )
}

// Grand chiffre + libellé, pour les statistiques du tableau de bord.
export function Stat({ value, label, sub, tone = 'ink' }) {
  const color =
    tone === 'blush' ? 'text-blush-600' : tone === 'sage' ? 'text-sage-600' : 'text-ink'
  return (
    <div>
      <p className={`font-display text-3xl font-semibold leading-none ${color}`}>{value}</p>
      <p className="mt-1.5 text-sm font-medium text-ink/70">{label}</p>
      {sub && <p className="text-xs text-ink/45">{sub}</p>}
    </div>
  )
}

// Fenêtre modale centrée, fermée par la touche Échap ou un clic sur le fond.
export function Modal({ open, onClose, title, children, footer }) {
  useEffect(() => {
    if (!open) return undefined
    const onKey = (e) => e.key === 'Escape' && onClose()
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [open, onClose])

  if (!open) return null
  return (
    <div
      className="fixed inset-0 z-40 flex items-end justify-center bg-ink/30 p-0 backdrop-blur-sm sm:items-center sm:p-4"
      onMouseDown={(e) => e.target === e.currentTarget && onClose()}
    >
      <div className="animate-fade-up w-full max-w-lg overflow-hidden rounded-t-3xl bg-cream shadow-soft sm:rounded-2xl">
        <div className="flex items-center justify-between border-b border-blush-100 px-5 py-4">
          <h2 className="font-display text-xl font-semibold text-ink">{title}</h2>
          <button
            type="button"
            onClick={onClose}
            className="rounded-full p-1.5 text-ink/40 transition hover:bg-blush-50 hover:text-ink"
            aria-label="Fermer"
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M18 6 6 18M6 6l12 12" strokeLinecap="round" />
            </svg>
          </button>
        </div>
        <div className="max-h-[70vh] overflow-y-auto px-5 py-4">{children}</div>
        {footer && (
          <div className="flex justify-end gap-2 border-t border-blush-100 bg-white/50 px-5 py-3">
            {footer}
          </div>
        )}
      </div>
    </div>
  )
}
