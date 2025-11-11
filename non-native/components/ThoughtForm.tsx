import { useState, useEffect } from 'react';
import {
  StyleSheet,
  TextInput,
  View,
  TouchableOpacity,
  Alert,
  ScrollView,
  Platform,
} from 'react-native';
import { useRouter, Stack } from 'expo-router';
import { ThemedView } from '@/components/themed-view';
import { ThemedText } from '@/components/themed-text';
import { Thought } from '@/types/thought';
import { addThought, updateThought } from '@/data/thoughts';
import { IconSymbol } from '@/components/ui/icon-symbol';
import { useThemeColor } from '@/hooks/use-theme-color';
import * as Haptics from 'expo-haptics';

interface ThoughtFormProps {
  thought?: Thought;
}

export function ThoughtForm({ thought }: ThoughtFormProps) {
  const router = useRouter();
  const isEditing = !!thought;

  const [title, setTitle] = useState(thought?.title || '');
  const [content, setContent] = useState(thought?.content || '');
  const [mood, setMood] = useState(thought?.mood || '');
  const [topic, setTopic] = useState(thought?.topic || '');
  const [intensity, setIntensity] = useState(thought?.intensity || 3);
  const [showErrorAlert, setShowErrorAlert] = useState(false);
  const [validationErrors, setValidationErrors] = useState<string[]>([]);

  const textColor = useThemeColor({}, 'text');
  const backgroundColor = useThemeColor({}, 'background');
  const placeholderColor = Platform.select({
    ios: '#8E8E93',
    default: '#999',
  });

  const validate = (): boolean => {
    const errors: string[] = [];

    if (title.length === 0) {
      errors.push('Title is required');
    } else if (title.length < 3) {
      errors.push('Title must be at least 3 characters long');
    }

    if (content.length === 0) {
      errors.push('Content is required');
    } else if (content.length < 3) {
      errors.push('Content must be at least 3 characters long');
    }

    if (mood.length === 0) {
      errors.push('Mood is required');
    } else if (mood.length < 3) {
      errors.push('Mood must be at least 3 characters long');
    }

    if (topic.length === 0) {
      errors.push('Topic is required');
    } else if (topic.length < 3) {
      errors.push('Topic must be at least 3 characters long');
    }

    setValidationErrors(errors);
    return errors.length === 0;
  };

  const saveThought = () => {
    if (!validate()) {
      setShowErrorAlert(true);
      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Error);
      return;
    }

    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);

    if (isEditing && thought) {
      const updatedThought: Thought = {
        ...thought,
        title,
        content,
        mood,
        topic,
        intensity,
      };
      updateThought(updatedThought);
    } else {
      addThought({
        title,
        content,
        mood,
        topic,
        intensity,
      });
    }

    router.back();
  };

  const decreaseIntensity = () => {
    if (intensity > 1) {
      Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
      setIntensity(intensity - 1);
    }
  };

  const increaseIntensity = () => {
    if (intensity < 5) {
      Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
      setIntensity(intensity + 1);
    }
  };

  useEffect(() => {
    if (showErrorAlert && validationErrors.length > 0) {
      Alert.alert(
        'Validation Errors',
        validationErrors.map((error) => `• ${error}`).join('\n'),
        [{ text: 'OK', onPress: () => setShowErrorAlert(false) }]
      );
    }
  }, [showErrorAlert, validationErrors]);

  return (
    <>
      <Stack.Screen
        options={{
          title: isEditing ? 'Edit thought' : 'Add a thought',
          headerShown: true,
          headerTitleStyle: {
            fontSize: 17,
            fontWeight: '600',
          },
          headerTitleAlign: 'center',
          headerRight: () => (
            <TouchableOpacity style={styles.saveButton} onPress={saveThought}>
              <ThemedText style={styles.saveButtonText}>
                {isEditing ? 'Save' : 'Create'}
              </ThemedText>
            </TouchableOpacity>
          ),
        }}
      />
      <ThemedView style={[styles.container, { backgroundColor }]}>
        <ScrollView
          style={styles.scrollView}
          contentContainerStyle={styles.formContent}
        >
          <View style={styles.section}>
            <View style={styles.inputContainer}>
              <TextInput
                style={[styles.input, { color: textColor }]}
                placeholder='Title'
                placeholderTextColor={placeholderColor}
                value={title}
                onChangeText={setTitle}
              />
              {title.length > 0 && (
                <TouchableOpacity
                  onPress={() => setTitle('')}
                  style={styles.clearButton}
                >
                  <IconSymbol
                    name='xmark.circle.fill'
                    size={20}
                    color='#8E8E93'
                  />
                </TouchableOpacity>
              )}
            </View>

            <View style={styles.textAreaContainer}>
              <TextInput
                style={[styles.textArea, { color: textColor }]}
                placeholder='Elaborate your thought here...'
                placeholderTextColor={placeholderColor}
                value={content}
                onChangeText={setContent}
                multiline
                textAlignVertical='top'
              />
            </View>

            <View style={styles.inputContainer}>
              <TextInput
                style={[styles.input, { color: textColor }]}
                placeholder='Mood'
                placeholderTextColor={placeholderColor}
                value={mood}
                onChangeText={setMood}
              />
              {mood.length > 0 && (
                <TouchableOpacity
                  onPress={() => setMood('')}
                  style={styles.clearButton}
                >
                  <IconSymbol
                    name='xmark.circle.fill'
                    size={20}
                    color='#8E8E93'
                  />
                </TouchableOpacity>
              )}
            </View>

            <View style={styles.inputContainer}>
              <TextInput
                style={[styles.input, { color: textColor }]}
                placeholder='Topic'
                placeholderTextColor={placeholderColor}
                value={topic}
                onChangeText={setTopic}
              />
              {topic.length > 0 && (
                <TouchableOpacity
                  onPress={() => setTopic('')}
                  style={styles.clearButton}
                >
                  <IconSymbol
                    name='xmark.circle.fill'
                    size={20}
                    color='#8E8E93'
                  />
                </TouchableOpacity>
              )}
            </View>

            <View style={styles.stepperContainer}>
              <ThemedText style={styles.stepperLabel}>
                Intensity: {intensity}
              </ThemedText>
              <View style={styles.stepperControls}>
                <TouchableOpacity
                  style={[
                    styles.stepperButton,
                    intensity === 1 && styles.stepperButtonDisabled,
                  ]}
                  onPress={decreaseIntensity}
                  disabled={intensity === 1}
                >
                  <IconSymbol
                    name='minus'
                    size={16}
                    color={intensity === 1 ? '#C7C7CC' : textColor}
                  />
                </TouchableOpacity>
                <ThemedText style={styles.intensityValue}>
                  {intensity}
                </ThemedText>
                <TouchableOpacity
                  style={[
                    styles.stepperButton,
                    intensity === 5 && styles.stepperButtonDisabled,
                  ]}
                  onPress={increaseIntensity}
                  disabled={intensity === 5}
                >
                  <IconSymbol
                    name='plus'
                    size={16}
                    color={intensity === 5 ? '#C7C7CC' : textColor}
                  />
                </TouchableOpacity>
              </View>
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
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingTop: Platform.OS === 'ios' ? 60 : 20,
    paddingBottom: 16,
  },
  headerTitle: {
    fontSize: 17,
    fontWeight: '600',
  },
  saveButton: {
    paddingHorizontal: 16,
    paddingVertical: 8,
  },
  saveButtonText: {
    color: '#007AFF',
    fontSize: 17,
    fontWeight: '600',
  },
  scrollView: {
    flex: 1,
  },
  formContent: {
    padding: 16,
  },
  section: {
    gap: 16,
  },
  inputContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(0, 0, 0, 0.1)',
    paddingBottom: 8,
  },
  input: {
    flex: 1,
    fontSize: 17,
    paddingVertical: 8,
  },
  clearButton: {
    padding: 4,
  },
  textAreaContainer: {
    minHeight: 150,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(0, 0, 0, 0.1)',
    paddingBottom: 8,
  },
  textArea: {
    flex: 1,
    fontSize: 17,
    paddingVertical: 8,
    minHeight: 150,
  },
  stepperContainer: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: 8,
  },
  stepperLabel: {
    fontSize: 17,
  },
  stepperControls: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 16,
  },
  stepperButton: {
    width: 32,
    height: 32,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: 'rgba(0, 0, 0, 0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  stepperButtonDisabled: {
    opacity: 0.5,
  },
  intensityValue: {
    fontSize: 17,
    fontWeight: '600',
    minWidth: 20,
    textAlign: 'center',
  },
});
