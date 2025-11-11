import { useLocalSearchParams } from 'expo-router';
import { ThoughtForm } from '@/components/ThoughtForm';
import { getThoughts } from '@/data/thoughts';

export default function EditThoughtScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const thoughts = getThoughts();
  const thought = thoughts.find((t) => t.id === id);

  if (!thought) {
    return null;
  }

  return <ThoughtForm thought={thought} />;
}
