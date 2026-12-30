<script setup lang="ts">
import { useNuiMessage } from '../utils/nui'

useNuiMessage('sound', ({ file, volume }) => {
  const audio = new Audio(`sounds/${file}`)
  audio.volume = Math.min(Math.max(volume, 0), 1)
  audio.play().catch(() => {})
})
</script>

<template></template>
