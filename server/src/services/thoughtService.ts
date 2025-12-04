import prisma from '../config/database';
import logger from '../utils/logger';
import {
  Thought,
  CreateThoughtInput,
  UpdateThoughtInput,
} from '../types/thought';

export class ThoughtService {
  async getAllThoughts(): Promise<Thought[]> {
    logger.debug('Fetching all thoughts');
    try {
      const thoughts = await prisma.thought.findMany({
        orderBy: { timestamp: 'desc' },
      });
      logger.debug(`Retrieved ${thoughts.length} thoughts`);
      return thoughts;
    } catch (error) {
      logger.error('Error fetching thoughts', { error });
      throw error;
    }
  }

  async getThoughtById(id: string): Promise<Thought | null> {
    logger.debug('Fetching thought by id', { id });
    try {
      const thought = await prisma.thought.findUnique({
        where: { id },
      });
      if (thought) {
        logger.debug('Thought found', { id });
      } else {
        logger.debug('Thought not found', { id });
      }
      return thought;
    } catch (error) {
      logger.error('Error fetching thought by id', { id, error });
      throw error;
    }
  }

  async createThought(data: CreateThoughtInput): Promise<Thought> {
    logger.debug('Creating thought', { data });
    try {
      const thought = await prisma.thought.create({
        data: {
          timestamp: data.timestamp,
          title: data.title,
          content: data.content,
          mood: data.mood,
          topic: data.topic,
          intensity: data.intensity,
        },
      });
      logger.debug('Thought created successfully', { id: thought.id });
      return thought;
    } catch (error) {
      logger.error('Error creating thought', { data, error });
      throw error;
    }
  }

  async updateThought(id: string, data: UpdateThoughtInput): Promise<Thought> {
    logger.debug('Updating thought', { id, data });
    try {
      const thought = await prisma.thought.update({
        where: { id },
        data: {
          ...(data.timestamp !== undefined && { timestamp: data.timestamp }),
          ...(data.title !== undefined && { title: data.title }),
          ...(data.content !== undefined && { content: data.content }),
          ...(data.mood !== undefined && { mood: data.mood }),
          ...(data.topic !== undefined && { topic: data.topic }),
          ...(data.intensity !== undefined && { intensity: data.intensity }),
        },
      });
      logger.debug('Thought updated successfully', { id: thought.id });
      return thought;
    } catch (error: any) {
      if (error?.code === 'P2025') {
        logger.warn('Thought not found for update', { id });
        throw new Error('Thought not found');
      }
      logger.error('Error updating thought', { id, data, error });
      throw error;
    }
  }

  async deleteThought(id: string): Promise<void> {
    logger.debug('Deleting thought', { id });
    try {
      const result = await prisma.thought.deleteMany({
        where: { id },
      });

      if (result.count === 0) {
        logger.info('Thought not found for deletion (already deleted)', { id });
      } else {
        logger.debug('Thought deleted successfully', { id });
      }
    } catch (error) {
      logger.error('Error deleting thought', { id, error });
      throw error;
    }
  }
}

export default new ThoughtService();
