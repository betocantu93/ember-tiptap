// Port of demos/src/Marks/Link (tiptap v3.35.2).
import Component from '@glimmer/component';
import Code from '@tiptap/extension-code';
import Document from '@tiptap/extension-document';
import Link from '@tiptap/extension-link';
import Paragraph from '@tiptap/extension-paragraph';
import Text from '@tiptap/extension-text';
import { EditorContent, useEditor, useEditorState } from 'ember-tiptap';

import './styles.scss';

export default class LinkDemo extends Component {
  editor = useEditor(this, {
    editable: true,
    extensions: [
      Document,
      Paragraph,
      Text,
      Code,
      Link.configure({
        openOnClick: false,
        autolink: true,
        markdownLinks: true,
        defaultProtocol: 'https',
        protocols: ['http', 'https'],
        isAllowedUri: (url, ctx) => {
          try {
            // construct URL
            const parsedUrl = url.includes(':')
              ? new URL(url)
              : new URL(`${ctx.defaultProtocol}://${url}`);

            // use default validation
            if (!ctx.defaultValidate(parsedUrl.href)) {
              return false;
            }

            // disallowed protocols
            const disallowedProtocols = ['ftp', 'file', 'mailto'];
            const protocol = parsedUrl.protocol.replace(':', '');

            if (disallowedProtocols.includes(protocol)) {
              return false;
            }

            // only allow protocols specified in ctx.protocols
            const allowedProtocols = ctx.protocols.map((p) => (typeof p === 'string' ? p : p.scheme));

            if (!allowedProtocols.includes(protocol)) {
              return false;
            }

            // disallowed domains
            const disallowedDomains = ['example-phishing.com', 'malicious-site.net'];
            const domain = parsedUrl.hostname;

            if (disallowedDomains.includes(domain)) {
              return false;
            }

            // all checks have passed
            return true;
          } catch {
            return false;
          }
        },
        shouldAutoLink: (url) => {
          try {
            // construct URL
            const parsedUrl = url.includes(':') ? new URL(url) : new URL(`https://${url}`);

            // only auto-link if the domain is not in the disallowed list
            const disallowedDomains = ['example-no-autolink.com', 'another-no-autolink.com'];
            const domain = parsedUrl.hostname;

            return !disallowedDomains.includes(domain);
          } catch {
            return false;
          }
        },
      }),
    ],
    content: `
        <p>
          Wow, this editor has support for links to the whole <a href="https://en.wikipedia.org/wiki/World_Wide_Web">world wide web</a>. We tested a lot of URLs and I think you can add *every URL* you want. Isn’t that cool? Let’s try <a href="https://statamic.com/">another one!</a> Yep, seems to work.
        </p>
        <p>
          By default every link will get a <code>rel="noopener noreferrer nofollow"</code> attribute. It’s configurable though.
        </p>
      `,
  });

  editorState = useEditorState(this, {
    editor: () => this.editor,
    selector: (ctx) => ({
      isLink: ctx.editor.isActive('link'),
    }),
  });

  get isLink() {
    return this.editorState.current.isLink;
  }

  setLink = () => {
    const previousUrl = this.editor.getAttributes('link')['href'] as string | undefined;
    const url = window.prompt('URL', previousUrl);

    // cancelled
    if (url === null) {
      return;
    }

    // empty
    if (url === '') {
      this.editor.chain().focus().extendMarkRange('link').unsetLink().run();

      return;
    }

    // update link
    try {
      this.editor.chain().focus().extendMarkRange('link').setLink({ href: url }).run();
    } catch (e) {
      alert((e as Error).message);
    }
  };

  unsetLink = () => this.editor.chain().focus().unsetLink().run();

  <template>
    <div class="control-group">
      <div class="button-group">
        <button type="button" {{on "click" this.setLink}} class={{if this.isLink "is-active"}}>
          Set link
        </button>
        <button type="button" {{on "click" this.unsetLink}} disabled={{if this.isLink false true}}>
          Unset link
        </button>
      </div>
    </div>
    <EditorContent @editor={{this.editor}} />
  </template>
}
