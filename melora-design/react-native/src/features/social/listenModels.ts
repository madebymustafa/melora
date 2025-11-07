/** A mock friend who can join a listening session. */
export type ListenFriend = {
  id: string;
  name: string;
  symbol: string;
  image?: string;
};

export const listenFriends: ListenFriend[] = [
  { id: 'maya', name: 'Maya Brooks', symbol: 'person.fill', image: 'avatar-person-01' },
  { id: 'theo', name: 'Theo Walker', symbol: 'figure.wave', image: 'avatar-person-02' },
  { id: 'nora', name: 'Nora Hayes', symbol: 'bird.fill', image: 'avatar-person-03' },
  { id: 'leo', name: 'Leo Grant', symbol: 'leaf.fill', image: 'avatar-person-04' },
  { id: 'iris', name: 'Iris Monroe', symbol: 'moon.stars.fill', image: 'avatar-person-05' },
];

/** Session settings controlled from the listeners sheet. */
export type SessionOptions = {
  allowReactions: boolean;
  allowMessages: boolean;
};
