export interface SoundMessage {
  action: 'sound'
  file: string
  volume: number
}

export type Palette = [string, string, string]

export interface TextMessage {
  action: 'text'
  lines: string[]
  duration: number
  colors?: Palette[]
}

export interface Spark {
  x: number
  y: number
  sprite: HTMLCanvasElement
  size: number
  phase: number
  speed: number
  delay: number
  drift: number
  fall: number
}

export interface Row {
  line: string
  size: number
  y: number
  width: number
  middle: number
  row: number
}

export type NuiMessage = SoundMessage | TextMessage
