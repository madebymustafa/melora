import { create } from 'zustand';

import { FeedMock, type FeedPost } from './feedModels';

type FeedState = {
  posts: FeedPost[];
  /** User ids whose posts are hidden from the timeline. */
  muted: string[];
};

/**
 * Session state for the social feed: the timeline, shared by the feed, the post
 * detail and the profiles so likes and bookmarks stay in sync.
 */
export const useFeedStore = create<FeedState>(() => ({
  posts: FeedMock.posts(),
  muted: [],
}));

export const feedActions = {
  add(post: FeedPost) {
    useFeedStore.setState((s) => ({ posts: [post, ...s.posts] }));
  },
  update(id: string, change: (post: FeedPost) => FeedPost) {
    useFeedStore.setState((s) => ({ posts: s.posts.map((p) => (p.id === id ? change(p) : p)) }));
  },
  toggleLike(id: string) {
    feedActions.update(id, (p) => ({ ...p, isLiked: !p.isLiked, likes: p.likes + (p.isLiked ? -1 : 1) }));
  },
  toggleSave(id: string) {
    feedActions.update(id, (p) => ({ ...p, isSaved: !p.isSaved, saves: p.saves + (p.isSaved ? -1 : 1) }));
  },
  toggleMute(userId: string) {
    useFeedStore.setState((s) => ({
      muted: s.muted.includes(userId) ? s.muted.filter((id) => id !== userId) : [...s.muted, userId],
    }));
  },
};
