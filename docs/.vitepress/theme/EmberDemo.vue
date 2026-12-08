<script setup lang="ts">
import { withBase } from 'vitepress';
import EmberMount from './EmberMount.vue';

defineProps<{
  /** Demo id: "<Category>/<Demo>", e.g. "Examples/Default" for examples/ember/app/demos/Examples/Default. */
  name: string;
}>();
</script>

<template>
  <!-- ember-demo: the docs smoke check finds demos by this class -->
  <div class="ember-demo">
    <div class="ember-demo__bar">
      <span>Live demo</span>
      <a :href="`https://github.com/betocantu93/ember-tiptap/tree/main/examples/ember/app/demos/${name}`" target="_blank" rel="noreferrer">Source</a>
    </div>
    <ClientOnly>
      <EmberMount :name="name" />
      <template #fallback>
        <div class="ember-demo__placeholder">Loading demo…</div>
      </template>
    </ClientOnly>
  </div>
</template>
