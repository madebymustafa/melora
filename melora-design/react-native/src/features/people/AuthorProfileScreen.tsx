import { repo } from '@/core/repository';
import { ScreenHeader } from '@/ui';

import { PersonProfileScaffold } from './PersonProfileScaffold';

export type AuthorProfileScreenProps = { authorId: string };

/** Profile of an author: bio, follower stats and all of their titles. */
export function AuthorProfileScreen({ authorId }: AuthorProfileScreenProps) {
  const author = repo.author(authorId);
  if (!author) {
    return <ScreenHeader title="Author" />;
  }
  return (
    <PersonProfileScaffold
      name={author.name}
      roleLabel="Author"
      avatarSymbol={author.avatarSymbol}
      avatarImage={author.avatarImage}
      avatarSeed={author.id}
      bio={author.bio}
      followers={author.followers}
      books={repo.booksByAuthor(author.id)}
      caption={(book) => `Narrated by: ${repo.narrator(book.narratorId)?.name ?? ''}`}
      showsAskAI
      releaseNote="New Release Coming: “Nexus”"
    />
  );
}
