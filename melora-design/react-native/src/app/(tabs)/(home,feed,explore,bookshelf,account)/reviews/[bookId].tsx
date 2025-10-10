import { useLocalSearchParams } from 'expo-router';
import { RatingReviewsScreen } from '@/features/reviews/RatingReviewsScreen';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <RatingReviewsScreen bookId={bookId ?? ''} />;
}
