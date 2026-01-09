import { Host, Image, Menu, Picker, Text } from '@expo/ui/swift-ui';
import { tag } from '@expo/ui/swift-ui/modifiers';

import { useColors } from '@/theme';

import type { SortMenuProps } from './SortMenu.types';

export type { SortMenuProps } from './SortMenu.types';

/** Toolbar sort button that opens a native menu with a checked picker. */
export function SortMenu({ options, selectedIndex, onChange }: SortMenuProps) {
  const colors = useColors();
  return (
    <Host matchContents>
      <Menu label={<Image systemName="arrow.up.arrow.down" size={17} color={colors.foreground} />}>
        <Picker label="Sort" selection={selectedIndex} onSelectionChange={(i: number) => onChange(i)}>
          {options.map((option, i) => (
            <Text key={option} modifiers={[tag(i)]}>
              {option}
            </Text>
          ))}
        </Picker>
      </Menu>
    </Host>
  );
}
