import { onBeforeUnmount, onMounted } from 'vue'
import type { NuiMessage } from './types'

type Message<A extends NuiMessage['action']> = Extract<NuiMessage, { action: A }>

export function useNuiMessage<A extends NuiMessage['action']>(action: A, handler: (message: Message<A>) => void) {
  const listener = ({ data }: MessageEvent<NuiMessage>) => {
    if (data.action === action) handler(data as Message<A>)
  }

  onMounted(() => window.addEventListener('message', listener))
  onBeforeUnmount(() => window.removeEventListener('message', listener))
}
