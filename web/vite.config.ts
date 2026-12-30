import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vite'

const page = (name: string) => fileURLToPath(new URL(name, import.meta.url))

export default defineConfig({
  base: './',
  build: {
    rollupOptions: {
      input: { index: page('index.html'), text: page('text.html') },
    },
  },
})
