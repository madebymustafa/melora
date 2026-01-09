import { DropdownMenu, DropdownMenuItem, Host, RNHostView, Text } from '@expo/ui/jetpack-compose';
import { useState } from 'react';

import { HeaderIconButton } from '@/ui';

import type { SortMenuProps } from './SortMenu.types';

export type { SortMenuProps } from './SortMenu.types';

/** Toolbar sort button that opens a native Material dropdown menu. */
export function SortMenu({ options, selectedIndex, onChange }: SortMenuProps) {
  const [open, setOpen] = useState(false);
  return (
    <Host matchContents>
    <DropdownMenu expanded={open} onDismissRequest={() => setOpen(false)}>
      <DropdownMenu.Trigger>
        <RNHostView matchContents>
          <HeaderIconButton icon="arrow.up.arrow.down" accessibilityLabel="Sort" onPress={() => setOpen(true)} />
        </RNHostView>
      </DropdownMenu.Trigger>
      <DropdownMenu.Items>
        {options.map((option, i) => (
          <DropdownMenuItem
            key={option}
            onClick={() => {
              onChange(i);
              setOpen(false);
            }}>
            <DropdownMenuItem.Text>
              <Text>{i === selectedIndex ? `✓  ${option}` : option}</Text>
            </DropdownMenuItem.Text>
          </DropdownMenuItem>
        ))}
      </DropdownMenu.Items>
    </DropdownMenu>
    </Host>
  );
}
