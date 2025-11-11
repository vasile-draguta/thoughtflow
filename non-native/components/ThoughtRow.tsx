import { StyleSheet } from 'react-native';
import { ThemedText } from '@/components/themed-text';
import { ThemedView } from '@/components/themed-view';
import { Thought } from '@/types/thought';

interface ThoughtRowProps {
  thought: Thought;
}

export function ThoughtRow({ thought }: ThoughtRowProps) {
  if (!thought || !thought.timestamp) {
    return null;
  }

  const formattedDate = new Date(thought.timestamp).toLocaleDateString(
    'en-US',
    {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
    }
  );

  return (
    <ThemedView style={styles.container}>
      <ThemedText style={styles.title} numberOfLines={1}>
        {thought.title || 'Untitled'}
      </ThemedText>
      <ThemedText
        style={styles.content}
        numberOfLines={1}
        lightColor='#687076'
        darkColor='#9BA1A6'
      >
        {thought.content || ''}
      </ThemedText>
      <ThemedText style={styles.date} lightColor='#687076' darkColor='#9BA1A6'>
        {formattedDate}
      </ThemedText>
    </ThemedView>
  );
}

const styles = StyleSheet.create({
  container: {
    paddingVertical: 8,
    gap: 4,
  },
  title: {
    fontSize: 17,
    fontWeight: '600',
    lineHeight: 22,
  },
  content: {
    fontSize: 15,
    lineHeight: 20,
    opacity: 0.8,
  },
  date: {
    fontSize: 12,
    fontWeight: '500',
    textTransform: 'uppercase',
    letterSpacing: 0.5,
    marginTop: 2,
  },
});
