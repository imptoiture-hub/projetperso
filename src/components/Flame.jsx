// Logo flamme animé (SVG). Décoratif uniquement.
export default function Flame({ className = 'h-8 w-8', animate = true }) {
  return (
    <span className={`inline-flex ${className}`} aria-hidden="true">
      <svg
        viewBox="0 0 24 24"
        className={`h-full w-full origin-bottom drop-shadow-sm ${animate ? 'animate-flicker' : ''}`}
      >
        <defs>
          <linearGradient id="flameBody" x1="12" y1="22" x2="12" y2="2" gradientUnits="userSpaceOnUse">
            <stop offset="0" stopColor="#ea580c" />
            <stop offset="0.55" stopColor="#f97316" />
            <stop offset="1" stopColor="#fbbf24" />
          </linearGradient>
        </defs>
        <path
          fill="url(#flameBody)"
          d="M12 2c2.6 4.2 6 6.6 6 11.1A6 6 0 0 1 6 13.1c0-2.2 1-4.1 2.2-5.7C9 9.7 10.6 8.1 12 2z"
        />
        <path
          fill="#fde68a"
          d="M12 9.2c1.4 2 3 3.3 3 5.6a3 3 0 1 1-6 0c0-1.4 1.1-2.6 1.5-3.4.3-.6.9-1.3 1.5-2.2z"
        />
      </svg>
    </span>
  )
}
