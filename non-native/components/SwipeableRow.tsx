import React, { useImperativeHandle, forwardRef } from 'react';
import { View, StyleSheet, TouchableOpacity } from 'react-native';
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withSpring,
  runOnJS,
} from 'react-native-reanimated';
import { GestureDetector, Gesture } from 'react-native-gesture-handler';
import { IconSymbol } from '@/components/ui/icon-symbol';

interface SwipeableRowProps {
  children: React.ReactNode;
  onEdit: () => void;
  onDelete: () => void;
  onOpen?: () => void;
  onClose?: () => void;
}

export interface SwipeableRowRef {
  close: () => void;
}

const ACTION_WIDTH = 160;
const SWIPE_THRESHOLD = 80;

export const SwipeableRow = forwardRef<SwipeableRowRef, SwipeableRowProps>(
  ({ children, onEdit, onDelete, onOpen, onClose }, ref) => {
    const translateX = useSharedValue(0);
    const isOpen = useSharedValue(false);

    const closeRow = () => {
      translateX.value = withSpring(0, {
        damping: 20,
        stiffness: 300,
      });
      isOpen.value = false;
      if (onClose) {
        onClose();
      }
    };

    useImperativeHandle(ref, () => ({
      close: closeRow,
    }));

    const gesture = Gesture.Pan()
      .activeOffsetX([-5, 5])
      .failOffsetY([-20, 20])
      .onUpdate((e) => {
        const horizontalMovement = Math.abs(e.translationX);
        const verticalMovement = Math.abs(e.translationY);
        const isHorizontalSwipe =
          horizontalMovement > verticalMovement || isOpen.value;

        if (isHorizontalSwipe && e.translationX < 0) {
          translateX.value = Math.max(e.translationX, -ACTION_WIDTH);
        } else if (isHorizontalSwipe && e.translationX > 0 && isOpen.value) {
          translateX.value = Math.min(e.translationX, 0);
        }
      })
      .onEnd((e) => {
        const horizontalMovement = Math.abs(e.translationX);
        const verticalMovement = Math.abs(e.translationY);
        const isHorizontalSwipe =
          horizontalMovement > verticalMovement || isOpen.value;

        if (isHorizontalSwipe && e.translationX < -SWIPE_THRESHOLD) {
          translateX.value = withSpring(-ACTION_WIDTH, {
            damping: 20,
            stiffness: 300,
          });
          isOpen.value = true;
          if (onOpen) {
            runOnJS(onOpen)();
          }
        } else {
          runOnJS(closeRow)();
        }
      });

    const animatedRowStyle = useAnimatedStyle(() => {
      return {
        transform: [{ translateX: translateX.value }],
      };
    });

    const animatedActionsStyle = useAnimatedStyle(() => {
      return {
        transform: [{ translateX: translateX.value + ACTION_WIDTH }],
      };
    });

    return (
      <View style={styles.container}>
        <Animated.View style={[styles.actions, animatedActionsStyle]}>
          <TouchableOpacity
            style={styles.actionButton}
            onPress={() => {
              closeRow();
              onEdit();
            }}
          >
            <View style={[styles.circleButton, styles.editButton]}>
              <IconSymbol name='pencil' size={18} color='#000' />
            </View>
          </TouchableOpacity>
          <TouchableOpacity
            style={styles.actionButton}
            onPress={() => {
              closeRow();
              onDelete();
            }}
          >
            <View style={[styles.circleButton, styles.deleteButton]}>
              <IconSymbol name='trash' size={18} color='#fff' />
            </View>
          </TouchableOpacity>
        </Animated.View>
        <GestureDetector gesture={gesture}>
          <Animated.View style={animatedRowStyle}>{children}</Animated.View>
        </GestureDetector>
      </View>
    );
  }
);

SwipeableRow.displayName = 'SwipeableRow';

const styles = StyleSheet.create({
  container: {
    overflow: 'hidden',
  },
  actions: {
    position: 'absolute',
    right: 0,
    top: 0,
    bottom: 0,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 12,
    width: ACTION_WIDTH,
    paddingHorizontal: 16,
  },
  actionButton: {
    justifyContent: 'center',
    alignItems: 'center',
  },
  circleButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  editButton: {
    backgroundColor: '#FFD700',
  },
  deleteButton: {
    backgroundColor: '#FF3B30',
  },
});
