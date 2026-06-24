/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        // Rose poudré — couleur principale, chaleureuse et romantique.
        blush: {
          50: '#faf4f4',
          100: '#f3e7e8',
          200: '#e6cdcf',
          300: '#d2a8ac',
          400: '#bd8388',
          500: '#a86068',
          600: '#8f4d56',
          700: '#743f47',
          800: '#5c333a',
          900: '#4a2b30',
        },
        // Vert sauge — touches naturelles, statuts « validés ».
        sage: {
          50: '#f4f7f3',
          100: '#e6ede2',
          200: '#cdd9c5',
          300: '#a9bd9d',
          400: '#86a177',
          500: '#6b8a5b',
          600: '#556f48',
          700: '#43583a',
          800: '#374731',
          900: '#2e3a2a',
        },
        // Doré champagne — accents précieux.
        gold: {
          100: '#f6eecf',
          200: '#ecdba6',
          300: '#e3cd97',
          400: '#d4b46a',
          500: '#c29c4a',
          600: '#a07f37',
          700: '#7d622b',
        },
        ink: '#3b332f',
        cream: '#fbf7f1',
      },
      fontFamily: {
        display: ['"Cormorant Garamond"', 'Georgia', 'ui-serif', 'serif'],
        body: ['"Inter"', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        script: ['"Great Vibes"', 'cursive'],
      },
      keyframes: {
        'fade-up': {
          '0%': { opacity: '0', transform: 'translateY(14px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        pop: {
          '0%': { transform: 'scale(0.85)', opacity: '0' },
          '60%': { transform: 'scale(1.06)' },
          '100%': { transform: 'scale(1)', opacity: '1' },
        },
        float: {
          '0%, 100%': { transform: 'translateY(0)' },
          '50%': { transform: 'translateY(-6px)' },
        },
      },
      animation: {
        'fade-up': 'fade-up 0.5s ease-out both',
        pop: 'pop 0.35s ease-out both',
        float: 'float 4s ease-in-out infinite',
      },
      boxShadow: {
        soft: '0 12px 40px -12px rgba(74, 43, 48, 0.25)',
        card: '0 1px 2px rgba(59, 51, 47, 0.04), 0 8px 24px -16px rgba(59, 51, 47, 0.3)',
      },
    },
  },
  plugins: [],
}
