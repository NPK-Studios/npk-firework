<script setup lang="ts">
import { useTemplateRef } from 'vue'
import { useNuiMessage } from '../utils/nui'
import { HEIGHT, WIDTH, play } from '../utils/sky'

const canvas = useTemplateRef('canvas')

useNuiMessage('text', ({ lines, duration, colors }) => {
  if (canvas.value) void play(canvas.value, lines, duration, colors ?? [])
})
</script>

<template>
  <canvas ref="canvas" :width="WIDTH" :height="HEIGHT" />
</template>

<style scoped>
canvas {
  display: block;
}
</style>
