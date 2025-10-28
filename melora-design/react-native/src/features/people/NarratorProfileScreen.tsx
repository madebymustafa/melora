import { repo } from '@/core/repository';
import { ScreenHeader } from '@/ui';

import { PersonProfileScaffold } from './PersonProfileScaffold';

export type NarratorProfileScreenProps = { narratorId: string };

/** Profile of a narrator: bio, follower stats and every title they have voiced. */
export function NarratorProfileScreen({ narratorId }: NarratorProfileScreenProps) {
  const narrator = repo.narrator(narratorId);
  if (!narrator) {
    return <ScreenHeader title="Narrator" />;
  }
  return (
    <PersonProfileScaffold
      name={narrator.name}
      roleLabel="Narrator"
      avatarSymbol={narrator.avatarSymbol}
      avatarImage={narrator.avatarImage}
      avatarSeed={narrator.id}
      bio={narrator.bio}
      followers={narrator.followers}
      books={repo.booksByNarrator(narrator.id)}
      caption={(book) => `Written by: ${repo.author(book.authorId)?.name ?? ''}`}
    />
  );
}
