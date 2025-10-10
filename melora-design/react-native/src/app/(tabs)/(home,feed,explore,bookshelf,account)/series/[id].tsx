import { useLocalSearchParams } from 'expo-router';
import { SeriesDetailScreen } from '@/features/book/SeriesDetailScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <SeriesDetailScreen seriesId={id ?? ''} />;
}
