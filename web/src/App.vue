<script setup lang="ts">
import SkyText from './components/SkyText.vue'
import SoundPlayer from './components/SoundPlayer.vue'

const dui = new URLSearchParams(window.location.search).has('dui')
</script>

<template>
  <SkyText v-if="dui" />
  <SoundPlayer v-else />
</template>
