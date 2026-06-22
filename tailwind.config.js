/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        flame: {
          50: '#fff7ed',
          100: '#ffedd5',
          200: '#fed7aa',
          300: '#fdba74',
          400: '#fb923c',
          500: '#f97316',
          600: '#ea580c',
          700: '#c2410c',
          800: '#9a3412',
          900: '#7c2d12',
        },
        ember: {
          400: '#f43f5e',
          500: '#e11d48',
          600: '#be123c',
        },
      },
      fontFamily: {
        display: ['"Poppins"', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        body: ['"Inter"', 'ui-sans-serif', 'system-ui', 'sans-serif'],
      },
      keyframes: {
        flicker: {
          '0%, 100%': { transform: 'scale(1) rotate(-1deg)', opacity: '1' },
          '25%': { transform: 'scale(1.05) rotate(1deg)', opacity: '0.92' },
          '50%': { transform: 'scale(0.97) rotate(-1deg)', opacity: '1' },
          '75%': { transform: 'scale(1.03) rotate(1deg)', opacity: '0.95' },
        },
        'fade-up': {
          '0%': { opacity: '0', transform: 'translateY(16px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        'pop': {
          '0%': { transform: 'scale(0.8)', opacity: '0' },
          '60%': { transform: 'scale(1.08)' },
          '100%': { transform: 'scale(1)', opacity: '1' },
        },
      },
      animation: {
        flicker: 'flicker 2.5s ease-in-out infinite',
        'fade-up': 'fade-up 0.5s ease-out both',
        pop: 'pop 0.35s ease-out both',
      },
    },
  },
  plugins: [],
}
