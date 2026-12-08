import { demoIds } from '#app/demos/index.ts';

<template>
  <main class="demo-index">
    <h1>ember-tiptap examples</h1>
    <ul>
      {{#each demoIds as |id|}}
        <li><a href="/src/{{id}}/Ember/">{{id}}</a></li>
      {{/each}}
    </ul>
  </main>
</template>
