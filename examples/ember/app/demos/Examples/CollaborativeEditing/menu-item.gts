import type { TOC } from '@ember/component/template-only';
import remixiconUrl from 'remixicon/fonts/remixicon.symbol.svg';

import './menu-item.scss';

export interface MenuItemSignature {
  Args: {
    icon: string;
    title: string;
    action: () => void;
    isActive?: boolean;
  };
}

const href = (icon: string) => `${remixiconUrl}#ri-${icon}`;

const MenuItem: TOC<MenuItemSignature> = <template>
  <button type="button" class="menu-item{{if @isActive ' is-active'}}" {{on "click" @action}} title={{@title}}>
    <svg class="remix">
      <use href={{href @icon}} />
    </svg>
  </button>
</template>;

export default MenuItem;
