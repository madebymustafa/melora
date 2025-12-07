import { useLocalSearchParams } from 'expo-router';
import { nav } from '@/navigation/nav';
import { WriteReviewFlow } from '@/features/reviews/WriteReviewFlow';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <WriteReviewFlow bookId={bookId ?? ''} onFinish={nav.back} />;
}
