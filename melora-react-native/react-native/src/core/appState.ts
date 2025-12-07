import { create } from 'zustand';

/** Small cross-screen session state (mock; not persisted). */
type AppState = {
  /** Books the user wrote a review for (the detail screen shows a check). */
  reviewedBookIds: string[];
  markReviewed: (bookId: string) => void;
  /** Set after a mock purchase on the paywall. */
  isPremium: boolean;
  setPremium: (value: boolean) => void;
};

export const useAppState = create<AppState>((set) => ({
  reviewedBookIds: [],
  markReviewed: (bookId) =>
    set((s) => (s.reviewedBookIds.includes(bookId) ? s : { reviewedBookIds: [...s.reviewedBookIds, bookId] })),
  isPremium: false,
  setPremium: (isPremium) => set({ isPremium }),
}));
