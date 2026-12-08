export interface TNote {
  id: string;
  content: string;
}

export const note: TNote = {
  id: 'note-1',
  content: `
  <p>Some random note text</p>
  <vue-component count="0"></vue-component>
  `,
};
