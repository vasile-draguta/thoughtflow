import { Thought } from '../types/thought';
import initialThoughtsData from '@/assets/data/thoughts.json';

function generateUUID(): string {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
    const r = (Math.random() * 16) | 0;
    const v = c === 'x' ? r : (r & 0x3) | 0x8;
    return v.toString(16);
  });
}

export const initialThoughts: Thought[] = initialThoughtsData;

let thoughts: Thought[] = [...initialThoughts];

const ensureInitialized = () => {
  if (thoughts.length === 0) {
    thoughts = [...initialThoughts];
  }
};

export const getThoughts = () => {
  ensureInitialized();
  return thoughts;
};
export const setThoughts = (newThoughts: Thought[]) => {
  thoughts = newThoughts;
};
export const addThought = (thought: Omit<Thought, 'id' | 'timestamp'>) => {
  const newThought: Thought = {
    ...thought,
    id: generateUUID(),
    timestamp: new Date().toISOString(),
  };
  thoughts = [...thoughts, newThought];
  return newThought;
};
export const updateThought = (updatedThought: Thought) => {
  thoughts = thoughts.map((t) =>
    t.id === updatedThought.id ? updatedThought : t
  );
};
export const deleteThought = (id: string) => {
  thoughts = thoughts.filter((t) => t.id !== id);
};
