import './text.css'
import type { Palette, Row, Spark, TextMessage } from './types'

function context(element: HTMLCanvasElement, settings?: CanvasRenderingContext2DSettings) {
  const c = element.getContext('2d', settings)
  if (!c) throw new Error('2d context unavailable')
  return c
}

const canvas = document.querySelector<HTMLCanvasElement>('#sky')!
const ctx = context(canvas)
const W = canvas.width
const H = canvas.height
const FORM = 1200
const FALL = 2800
const STEP = 9
const WHITE = '255,235,190'
const DEFAULT: Palette = ['#fff6cf', '#ffc940', '#ff7a2a']

const rgb = (hex: string) => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16)).join(',')

function glow(color: string) {
  const sprite = document.createElement('canvas')
  sprite.width = sprite.height = 32
  const c = context(sprite)
  const g = c.createRadialGradient(16, 16, 0, 16, 16, 16)
  g.addColorStop(0, 'rgba(255,255,255,1)')
  g.addColorStop(0.2, `rgba(${color},1)`)
  g.addColorStop(0.45, `rgba(${color},0.3)`)
  g.addColorStop(1, `rgba(${color},0)`)
  c.fillStyle = g
  c.fillRect(0, 0, 32, 32)
  return sprite
}

const white = glow(WHITE)

function layer() {
  const element = document.createElement('canvas')
  element.width = W
  element.height = H
  const c = context(element, { willReadFrequently: true })
  c.textAlign = 'center'
  c.textBaseline = 'alphabetic'
  c.lineJoin = 'round'
  return c
}

function spark(x: number, y: number, sprite: HTMLCanvasElement, size: number): Spark {
  return {
    x, y, sprite, size,
    phase: Math.random() * Math.PI * 2,
    speed: 90 + Math.random() * 120,
    delay: Math.random() * 300,
    drift: Math.random() * 60 - 30,
    fall: 60 + Math.random() * 180,
  }
}

function layout(lines: string[]): Row[] {
  const measure = layer()
  const heights = lines.map((_, index) => index === lines.length - 1 && lines.length > 1 ? 1.7 : 1)
  const total = heights.reduce((sum, height) => sum + height, 0)
  let top = 20

  return lines.map((line, index) => {
    const row = (H - 60) * heights[index]! / total
    measure.font = '100px Lobster'
    const box = measure.measureText(line)
    const tall = box.actualBoundingBoxAscent + box.actualBoundingBoxDescent
    const size = 100 * Math.min(row * 0.86 / tall, (W - 120) / box.width)
    const y = top + (row - tall * size / 100) / 2 + box.actualBoundingBoxAscent * size / 100

    top += row

    return { line, size, y, width: box.width * size / 100, middle: top - row / 2, row }
  })
}

function rosette(sparks: Spark[], cx: number, cy: number, radius: number, sprite: HTMLCanvasElement) {
  for (let ray = 0; ray < 16; ray++) {
    const angle = ray / 16 * Math.PI * 2
    const reach = radius * (ray % 2 ? 0.7 : 1)

    for (let i = 2; i <= 9; i++) {
      const r = reach * i / 9
      sparks.push(spark(cx + Math.cos(angle) * r, cy + Math.sin(angle) * r, i > 7 ? white : sprite, 6 + i * 1.5))
    }
  }
}

function build(lines: string[], colors: Palette[]) {
  const rows = layout(lines)
  const solid = layer()
  const sparks: Spark[] = []

  rows.forEach(({ line, size, y }, index) => {
    const palette = colors[index] || DEFAULT
    const sprite = glow(rgb(palette[1]))
    const font = `${size}px Lobster`
    const mask = layer()
    const gradient = solid.createLinearGradient(0, y - size * 0.75, 0, y + size * 0.2)

    gradient.addColorStop(0, palette[0])
    gradient.addColorStop(0.45, palette[1])
    gradient.addColorStop(1, palette[2])

    solid.font = font
    solid.shadowColor = palette[2]
    solid.shadowBlur = 30
    solid.fillStyle = gradient
    solid.fillText(line, W / 2, y)
    solid.shadowBlur = 0
    solid.lineWidth = 2
    solid.strokeStyle = 'rgba(255,255,255,0.9)'
    solid.strokeText(line, W / 2, y)

    mask.font = font
    mask.fillText(line, W / 2, y)
    const pixels = mask.getImageData(0, 0, W, H).data

    for (let py = 0; py < H; py += STEP) {
      for (let px = 0; px < W; px += STEP) {
        if (pixels[(py * W + px) * 4 + 3]! > 128) {
          const bright = Math.random() < 0.12
          sparks.push(spark(px, py, bright ? white : sprite, bright ? 22 : 12))
        }
      }
    }
  })

  const last = rows[rows.length - 1]
  const side = last ? (W - last.width) / 2 : 0

  if (last && side > 160) {
    const radius = Math.min(side / 2 - 20, last.row / 2 - 10)
    rosette(sparks, side / 2, last.middle, radius, glow(rgb((colors[0] || DEFAULT)[1])))
    rosette(sparks, W - side / 2, last.middle, radius, glow(rgb((colors[1] || DEFAULT)[1])))
  }

  return { solid: solid.canvas, sparks }
}

const clamp = (value: number) => Math.min(Math.max(value, 0), 1)

async function play(lines: string[], duration: number, colors: Palette[]) {
  await document.fonts.load('100px Lobster', lines.join(''))

  const { solid, sparks } = build(lines, colors)
  const began = performance.now()

  function frame(now: number) {
    const time = now - began
    const fall = clamp((time - (duration - FALL)) / FALL)

    ctx.clearRect(0, 0, W, H)

    if (time >= duration) {
      return
    }

    ctx.globalAlpha = clamp((time - FORM * 0.75) / 700) * clamp(1 - fall * 2.5) * (0.88 + 0.07 * Math.sin(now / 260))
    ctx.drawImage(solid, 0, 0)
    ctx.globalCompositeOperation = 'lighter'

    for (const s of sparks) {
      const t = clamp((time - s.delay) / FORM)
      const ease = 1 - Math.pow(1 - t, 3)
      const x = W / 2 + (s.x - W / 2) * ease + s.drift * fall
      const y = H / 2 + (s.y - H / 2) * ease + s.fall * fall * fall
      const twinkle = 0.5 + 0.5 * Math.sin(now / s.speed + s.phase)
      const size = s.size * (0.7 + 0.5 * twinkle)

      ctx.globalAlpha = (0.25 + 0.75 * twinkle) * (1 - fall)
      ctx.drawImage(s.sprite, x - size / 2, y - size / 2, size, size)
    }

    ctx.globalAlpha = 1
    ctx.globalCompositeOperation = 'source-over'
    requestAnimationFrame(frame)
  }

  requestAnimationFrame(frame)
}

window.addEventListener('message', ({ data }: MessageEvent<TextMessage>) => {
  if (data.action === 'text') {
    void play(data.lines, data.duration, data.colors ?? [])
  }
})
