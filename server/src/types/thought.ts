export interface Thought {
  id: string;
  timestamp: Date;
  title: string;
  content: string;
  mood: string;
  topic: string;
  intensity: number;
  updatedAt: Date;
}

export interface CreateThoughtInput {
  timestamp: Date;
  title: string;
  content: string;
  mood: string;
  topic: string;
  intensity: number;
}

export interface UpdateThoughtInput {
  timestamp?: Date;
  title?: string;
  content?: string;
  mood?: string;
  topic?: string;
  intensity?: number;
}
