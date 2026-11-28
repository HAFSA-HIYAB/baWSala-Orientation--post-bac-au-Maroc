export default { darkMode: 'class', content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: { extend: { colors: { brand: { 50:'#eef2ff',100:'#e0e7ff',500:'#6366f1',600:'#4f46e5',700:'#4338ca',900:'#1e1b4b' } },
    fontFamily: { sans: ['"Segoe UI"','system-ui','"Noto Sans Arabic"','Tahoma','sans-serif'] },
    keyframes: { up: { from: { opacity: 0, transform: 'translateY(14px)' }, to: { opacity: 1, transform: 'none' } } }, animation: { up: 'up .5s ease both' } } }, plugins: [] }
