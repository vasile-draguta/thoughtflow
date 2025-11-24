import { Stack, useLocalSearchParams, useRouter } from 'expo-router';
import {
  ScrollView,
  StyleSheet,
  View,
  Platform,
  TouchableOpacity,
  Text,
} from 'react-native';
import { ThemedView } from '@/components/themed-view';
import { ThemedText } from '@/components/themed-text';
import { getThoughts } from '@/data/thoughts';
import { IconSymbol } from '@/components/ui/icon-symbol';
import { useThemeColor } from '@/hooks/use-theme-color';
import * as Haptics from 'expo-haptics';

function moodIcon(mood: string): string {
  const lowerMood = mood.toLowerCase();
  if (lowerMood === 'happy' || lowerMood === 'joyful')
    return 'face.smiling.fill';
  if (lowerMood === 'peaceful' || lowerMood === 'calm') return 'leaf.fill';
  if (lowerMood === 'anxious' || lowerMood === 'worried')
    return 'exclamationmark.triangle.fill';
  if (lowerMood === 'sad' || lowerMood === 'melancholic')
    return 'cloud.rain.fill';
  if (lowerMood === 'excited') return 'bolt.fill';
  if (lowerMood === 'grateful') return 'heart.fill';
  return 'circle.fill';
}

function moodColor(mood: string): string {
  const lowerMood = mood.toLowerCase();
  if (lowerMood === 'happy' || lowerMood === 'joyful') return '#FF9500';
  if (lowerMood === 'peaceful' || lowerMood === 'calm') return '#34C759';
  if (lowerMood === 'anxious' || lowerMood === 'worried') return '#FF3B30';
  if (lowerMood === 'sad' || lowerMood === 'melancholic') return '#5856D6';
  if (lowerMood === 'excited') return '#AF52DE';
  if (lowerMood === 'grateful') return '#FF2D55';
  return '#8E8E93';
}

export default function ThoughtDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const thoughts = getThoughts();
  const thought = thoughts.find((t) => t.id === id);
  const router = useRouter();
  const backgroundColor = useThemeColor({}, 'background');
  const groupedBackground = Platform.select({
    ios: backgroundColor,
    default: backgroundColor,
  });

  if (!thought) {
    return (
      <ThemedView style={styles.container}>
        <ThemedText>Thought not found</ThemedText>
      </ThemedView>
    );
  }

  const formattedDate = new Date(thought.timestamp).toLocaleDateString(
    'en-US',
    {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
    }
  );
  const formattedTime = new Date(thought.timestamp).toLocaleTimeString(
    'en-US',
    {
      hour: 'numeric',
      minute: '2-digit',
    }
  );

  const moodIconName = moodIcon(thought.mood);
  const moodColorValue = moodColor(thought.mood);

  return (
    <>
      <Stack.Screen
        options={{
          title: thought.title,
          headerShown: true,
          headerTitleStyle: {
            fontSize: 17,
            fontWeight: '600',
          },
          headerTitleAlign: 'center',
          headerLeft: () => (
            <TouchableOpacity
              onPress={() => {
                Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
                router.back();
              }}
              style={styles.backButton}
            >
              <IconSymbol name='chevron.left' size={18} color='#007AFF' />
              <Text style={styles.backButtonText}>Your Thoughts</Text>
            </TouchableOpacity>
          ),
        }}
      />
      <ThemedView
        style={[styles.container, { backgroundColor: groupedBackground }]}
      >
        <ScrollView
          style={styles.scrollView}
          contentContainerStyle={styles.scrollContent}
        >
          <View style={styles.badgesContainer}>
            <View
              style={[styles.badge, { backgroundColor: `${moodColorValue}26` }]}
            >
              <IconSymbol
                name={moodIconName as any}
                size={11}
                color={moodColorValue}
              />
              <ThemedText style={[styles.badgeText, { color: moodColorValue }]}>
                {thought.mood.charAt(0).toUpperCase() + thought.mood.slice(1)}
              </ThemedText>
            </View>

            <View
              style={[
                styles.badge,
                styles.intensityBadge,
                { backgroundColor: '#FF950026' },
              ]}
            >
              <IconSymbol name='flame.fill' size={11} color='#FF9500' />
              <View style={styles.intensityDots}>
                {[1, 2, 3, 4, 5].map((level) => (
                  <View
                    key={level}
                    style={[
                      styles.dot,
                      {
                        backgroundColor:
                          level <= thought.intensity
                            ? '#FF9500'
                            : 'rgba(142, 142, 147, 0.3)',
                      },
                    ]}
                  />
                ))}
              </View>
            </View>

            <View style={[styles.badge, { backgroundColor: '#007AFF26' }]}>
              <IconSymbol name='tag.fill' size={11} color='#007AFF' />
              <ThemedText style={[styles.badgeText, { color: '#007AFF' }]}>
                {thought.topic.charAt(0).toUpperCase() + thought.topic.slice(1)}
              </ThemedText>
            </View>
          </View>

          <View style={styles.divider} />

          <View style={styles.contentContainer}>
            <ThemedText style={styles.content}>{thought.content}</ThemedText>

            <View style={styles.timestampContainer}>
              <IconSymbol name='clock.fill' size={12} color='#8E8E93' />
              <ThemedText style={styles.timestamp}>
                {formattedDate} at {formattedTime}
              </ThemedText>
            </View>
          </View>
        </ScrollView>
      </ThemedView>
    </>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  scrollView: {
    flex: 1,
  },
  scrollContent: {
    paddingHorizontal: 24,
    paddingTop: 24,
    paddingBottom: 40,
  },
  badgesContainer: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'center',
    gap: 12,
    marginBottom: 16,
  },
  badge: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    height: 28,
    paddingHorizontal: 12,
    borderRadius: 14,
  },
  intensityBadge: {
    paddingHorizontal: 16,
  },
  badgeText: {
    fontSize: 12,
    fontWeight: '500',
  },
  intensityDots: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  dot: {
    width: 8,
    height: 8,
    borderRadius: 4,
  },
  divider: {
    height: 1,
    backgroundColor: 'rgba(0, 0, 0, 0.1)',
    marginVertical: 16,
  },
  contentContainer: {
    gap: 16,
  },
  content: {
    fontSize: 17,
    lineHeight: 24,
    letterSpacing: -0.4,
  },
  timestampContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    marginTop: 8,
  },
  timestamp: {
    fontSize: 12,
    color: '#8E8E93',
  },
  backButton: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 4,
    marginLeft: Platform.OS === 'ios' ? -8 : 0,
  },
  backButtonText: {
    color: '#007AFF',
    fontSize: 17,
    marginLeft: 2,
  },
});
