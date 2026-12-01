<script setup lang="ts">
import { useRouter } from 'vue-router'
import { onMounted } from 'vue'

const router = useRouter()

onMounted(() => {
  router.replace({ name: 'master-data-tanggung-jawab-utama' })
})
</script>

<template>
  <div class="d-flex align-center justify-center pa-12">
    <VProgressCircular indeterminate color="primary" />
  </div>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
