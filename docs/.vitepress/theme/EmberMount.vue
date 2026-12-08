<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue';

const props = defineProps<{ name: string }>();

const el = ref<HTMLElement>();
const error = ref<string>();
let result: { destroy(): void } | undefined;
let unmounted = false;

// Lazy: each demo (and Ember itself) is its own chunk, loaded only on pages that show a demo.
// The demos are the examples app's (examples/ember/app/demos/<Category>/<Demo>/index.gts).
const demos = import.meta.glob<{ default: object }>(
  '../../../examples/ember/app/demos/*/*/index.gts',
);

onMounted(async () => {
  const load = demos[`../../../examples/ember/app/demos/${props.name}/index.gts`];

  if (!load) {
    error.value = `No demo named "${props.name}" in examples/ember/app/demos.`;
    return;
  }

  try {
    const [{ mount }, demo] = await Promise.all([import('./mount-ember'), load()]);

    if (unmounted || !el.value) return;

    result = await mount(demo.default, el.value);
  } catch (e) {
    error.value = String(e);
    console.error(e);
  }
});

onBeforeUnmount(() => {
  unmounted = true;
  result?.destroy();
  result = undefined;
});
</script>

<template>
  <div v-if="error" class="ember-demo__error">{{ error }}</div>
  <div v-else ref="el" class="ember-demo__canvas tiptap-demo" :data-demo="name"></div>
</template>
