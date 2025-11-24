export interface Thought {
  id: string;
  timestamp: string; // ISO 8601 date string
  title: string;
  content: string;
  mood: string;
  topic: string;
  intensity: number; // 1-5
}
