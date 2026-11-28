import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
export default defineConfig({ plugins: [react()], base: './',
  build: { outDir: '../web_react', emptyOutDir: true, cssCodeSplit: false, rollupOptions: { output: { format: 'iife', inlineDynamicImports: true } } },
  server: { proxy: { '/api': 'http://localhost:8080' } } })
