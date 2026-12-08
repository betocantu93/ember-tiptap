import { Extension } from '@tiptap/core';

export type CustomStorage = {
  foo: number;
};

export const CustomExtension = Extension.create<object, CustomStorage>({
  name: 'custom',

  addStorage() {
    return {
      foo: 123,
    };
  },

  onUpdate() {
    this.storage.foo += 1;
  },
});
