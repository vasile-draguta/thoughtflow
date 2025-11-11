import { useRef, useState, useCallback, useEffect } from 'react';
import {
  StyleSheet,
  FlatList,
  TouchableOpacity,
  Alert,
  Platform,
  View,
} from 'react-native';
import { useRouter, Stack, useFocusEffect } from 'expo-router';
import { ThemedView } from '@/components/themed-view';
import { ThemedText } from '@/components/themed-text';
import { ThoughtRow } from '@/components/ThoughtRow';
import { SwipeableRow, SwipeableRowRef } from '@/components/SwipeableRow';
import { Thought } from '@/types/thought';
import {
  getThoughts,
  deleteThought as deleteThoughtData,
} from '@/data/thoughts';
import { useThemeColor } from '@/hooks/use-theme-color';
import { IconSymbol } from '@/components/ui/icon-symbol';
import * as Haptics from 'expo-haptics';

export default function HomeScreen() {
  const [thoughts, setThoughts] = useState<Thought[]>([]);
  const router = useRouter();
  const swipeableRefs = useRef<Map<string, SwipeableRowRef | null>>(new Map());
  const [openRowId, setOpenRowId] = useState<string | null>(null);
  const backgroundColor = useThemeColor({}, 'background');
  const listItemBackground = backgroundColor;
  const separatorColor = useThemeColor(
    { light: 'rgba(0, 0, 0, 0.1)', dark: 'rgba(255, 255, 255, 0.1)' },
    'text'
  );
  const groupedBackground = Platform.select({
    ios: backgroundColor,
    default: backgroundColor,
  });

  const loadThoughts = useCallback(() => {
    const loadedThoughts = getThoughts();
    setThoughts(loadedThoughts);
  }, []);

  useEffect(() => {
    loadThoughts();
  }, [loadThoughts]);

  useFocusEffect(
    useCallback(() => {
      loadThoughts();
    }, [loadThoughts])
  );

  const closeAllRows = () => {
    swipeableRefs.current.forEach((ref) => {
      if (ref) ref.close();
    });
    setOpenRowId(null);
  };

  const handleDelete = (thoughtId: string) => {
    closeAllRows();

    Alert.alert(
      'Delete Thought',
      'Are you sure you want to delete this thought? This action cannot be undone.',
      [
        {
          text: 'Cancel',
          style: 'cancel',
        },
        {
          text: 'Delete',
          style: 'destructive',
          onPress: () => {
            Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
            deleteThoughtData(thoughtId);
            setThoughts(getThoughts());
          },
        },
      ]
    );
  };

  const handleEdit = (thoughtId: string) => {
    closeAllRows();
    router.push(`/thought/${thoughtId}/edit`);
  };

  const handleRowOpen = (thoughtId: string) => {
    setOpenRowId(thoughtId);
    // Close all other rows when one opens
    swipeableRefs.current.forEach((ref, id) => {
      if (id !== thoughtId && ref) {
        ref.close();
      }
    });
  };

  const handleRowClose = () => {
    setOpenRowId(null);
  };

  return (
    <>
      <Stack.Screen
        options={{
          title: 'Your Thoughts',
          headerShown: true,
          headerTitleStyle: {
            fontSize: 17,
            fontWeight: '600',
          },
          headerTitleAlign: 'center',
          headerRight: () => (
            <TouchableOpacity
              style={styles.addButton}
              onPress={() => {
                Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
                router.push('/thought/create');
              }}
            >
              <View style={styles.addButtonIconContainer}>
                <IconSymbol name='plus.circle.fill' size={28} color='#007AFF' />
              </View>
            </TouchableOpacity>
          ),
        }}
      />
      <ThemedView
        style={[styles.container, { backgroundColor: groupedBackground }]}
      >
        <View style={styles.listWrapper}>
          <FlatList
            data={thoughts}
            keyExtractor={(item) => item.id}
            renderItem={({ item, index }) => (
              <View
                style={[
                  styles.listItemWrapper,
                  { backgroundColor: listItemBackground },
                  index === 0 && styles.listItemFirst,
                  index === thoughts.length - 1 && styles.listItemLast,
                ]}
              >
                {index > 0 && (
                  <View
                    style={[
                      styles.separator,
                      { backgroundColor: separatorColor },
                    ]}
                  />
                )}
                <SwipeableRow
                  ref={(ref) => {
                    if (ref) {
                      swipeableRefs.current.set(item.id, ref);
                    } else {
                      swipeableRefs.current.delete(item.id);
                    }
                  }}
                  onEdit={() => handleEdit(item.id)}
                  onDelete={() => handleDelete(item.id)}
                  onOpen={() => handleRowOpen(item.id)}
                  onClose={handleRowClose}
                  onPress={() => {
                    if (openRowId !== item.id) {
                      closeAllRows();
                      router.push(`/thought/${item.id}`);
                    }
                  }}
                >
                  <ThemedView style={styles.listItem}>
                    <ThoughtRow thought={item} />
                  </ThemedView>
                </SwipeableRow>
              </View>
            )}
            ListEmptyComponent={() => (
              <View style={styles.emptyContainer}>
                <ThemedText style={styles.emptyText}>
                  No thoughts yet
                </ThemedText>
                <ThemedText style={styles.emptySubtext}>
                  Tap the + button to add your first thought
                </ThemedText>
              </View>
            )}
            contentContainerStyle={styles.listContent}
            style={styles.list}
            scrollEnabled={true}
          />
        </View>
      </ThemedView>
    </>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  addButton: {
    justifyContent: 'center',
    alignItems: 'center',
    padding: 4,
    marginRight: 8,
  },
  addButtonIconContainer: {
    justifyContent: 'center',
    alignItems: 'center',
    width: 28,
    height: 28,
  },
  listWrapper: {
    flex: 1,
    marginHorizontal: Platform.OS === 'ios' ? 20 : 16,
    marginTop: Platform.OS === 'ios' ? 8 : 16,
  },
  list: {
    flex: 1,
  },
  listContent: {
    paddingBottom: 16,
    flexGrow: 1,
  },
  listItemWrapper: {
    overflow: 'hidden',
  },
  listItemFirst: {
    borderTopLeftRadius: 10,
    borderTopRightRadius: 10,
  },
  listItemLast: {
    borderBottomLeftRadius: 10,
    borderBottomRightRadius: 10,
  },
  separator: {
    height: StyleSheet.hairlineWidth,
    marginLeft: 16,
  },
  listItem: {
    paddingVertical: 12,
    paddingHorizontal: 16,
    backgroundColor: 'transparent',
  },
  emptyContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingVertical: 60,
  },
  emptyText: {
    fontSize: 18,
    fontWeight: '600',
    marginBottom: 8,
  },
  emptySubtext: {
    fontSize: 16,
    opacity: 0.7,
    textAlign: 'center',
  },
});
