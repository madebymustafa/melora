import type { Book } from '@/core/models';

/** A character the reader can chat with (id matches the character chat route). */
export type BookCharacter = { id: string; name: string; avatarImage: string };

/**
 * Stable portrait from the people avatars for characters without a dedicated
 * image. The same book and index always return the same photo.
 */
export function characterPortrait(bookId: string, index: number): string {
  const pool = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18];
  let seed = 0;
  for (const ch of bookId) seed = (seed * 31 + (ch.codePointAt(0) ?? 0)) % 2147483648;
  return `avatar-person-${String(pool[(seed + index * 5) % pool.length]).padStart(2, '0')}`;
}

/** Mock characters per book (the same ids as the character chat personas). */
export function charactersFor(book: Book): BookCharacter[] {
  switch (book.id) {
    case 'book-dune':
      return [
        { id: 'dune-paul', name: 'Paul Atreides', avatarImage: 'avatar-character-dune-paul' },
        { id: 'dune-chani', name: 'Chani', avatarImage: 'avatar-character-dune-chani' },
        { id: 'dune-duncan', name: 'Duncan Idaho', avatarImage: 'avatar-character-dune-duncan' },
        { id: 'dune-jessica', name: 'Lady Jessica', avatarImage: 'avatar-character-dune-jessica' },
        { id: 'dune-leto', name: 'Duke Leto Atreides', avatarImage: 'avatar-character-dune-leto' },
        { id: 'dune-baron', name: 'Baron Vladimir Harkonnen', avatarImage: 'avatar-character-dune-baron' },
      ];
    case 'book-oblomov':
      return [
        { id: 'oblomov-ilya', name: 'Ilya Oblomov', avatarImage: characterPortrait('book-oblomov', 0) },
        { id: 'oblomov-stolz', name: 'Andrei Stolz', avatarImage: characterPortrait('book-oblomov', 1) },
        { id: 'oblomov-olga', name: 'Olga Ilyinskaya', avatarImage: characterPortrait('book-oblomov', 2) },
      ];
    default:
      return [
        ['protagonist', 'The Protagonist'],
        ['mentor', 'The Mentor'],
        ['rival', 'The Rival'],
      ].map(([key, name], index) => ({ id: `${book.id}-${key}`, name, avatarImage: characterPortrait(book.id, index) }));
  }
}
