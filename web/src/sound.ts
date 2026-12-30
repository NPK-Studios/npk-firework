import type { SoundMessage } from './types'

window.addEventListener('message', ({ data }: MessageEvent<Partial<SoundMessage>>) => {
  if (data.action !== 'sound' || !data.file) return

  const audio = new Audio(`sounds/${data.file}`)
  audio.volume = Math.min(Math.max(data.volume ?? 1, 0), 1)
  audio.play().catch(() => {})
})
