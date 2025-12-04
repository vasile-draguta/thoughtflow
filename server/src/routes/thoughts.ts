import { Router, Request, Response } from 'express';
import { z } from 'zod';
import thoughtService from '../services/thoughtService';
import logger from '../utils/logger';
import { AppError } from '../middleware/errorHandler';

const router = Router();

const createThoughtSchema = z.object({
  timestamp: z.string().datetime(),
  title: z.string().min(1).max(200),
  content: z.string().min(1),
  mood: z.string().min(1),
  topic: z.string().min(1),
  intensity: z.number().int().min(0).max(10),
});

const updateThoughtSchema = z.object({
  timestamp: z.string().datetime().optional(),
  title: z.string().min(1).max(200).optional(),
  content: z.string().min(1).optional(),
  mood: z.string().min(1).optional(),
  topic: z.string().min(1).optional(),
  intensity: z.number().int().min(0).max(10).optional(),
});

router.get('/', async (req: Request, res: Response, next) => {
  try {
    logger.debug('GET /api/thoughts - Fetching all thoughts');
    const thoughts = await thoughtService.getAllThoughts();
    res.json(thoughts);
  } catch (error) {
    next(error);
  }
});

router.get('/:id', async (req: Request, res: Response, next) => {
  try {
    const { id } = req.params;
    const normalizedId = id.toLowerCase();
    logger.debug('GET /api/thoughts/:id - Fetching thought', {
      id,
      normalizedId,
    });
    const thought = await thoughtService.getThoughtById(normalizedId);

    if (!thought) {
      const error: AppError = new Error('Thought not found');
      error.statusCode = 404;
      throw error;
    }

    res.json(thought);
  } catch (error) {
    next(error);
  }
});

router.post('/', async (req: Request, res: Response, next) => {
  try {
    logger.debug('POST /api/thoughts - Creating thought', { body: req.body });
    const validatedData = createThoughtSchema.parse(req.body);

    const thought = await thoughtService.createThought({
      timestamp: new Date(validatedData.timestamp),
      title: validatedData.title,
      content: validatedData.content,
      mood: validatedData.mood,
      topic: validatedData.topic,
      intensity: validatedData.intensity,
    });

    res.status(201).json(thought);

    req.app.locals.io?.emit('thought:created', thought);
    logger.debug('Broadcasted thought:created event', { id: thought.id });
  } catch (error) {
    if (error instanceof z.ZodError) {
      const validationError: AppError = new Error('Validation error');
      validationError.statusCode = 400;
      logger.warn('Validation error', { errors: error.errors });
      return next(validationError);
    }
    next(error);
  }
});

router.put('/:id', async (req: Request, res: Response, next) => {
  try {
    const { id } = req.params;
    const normalizedId = id.toLowerCase();
    logger.debug('PUT /api/thoughts/:id - Updating thought', {
      id,
      normalizedId,
      body: req.body,
    });
    const validatedData = updateThoughtSchema.parse(req.body);

    const updateData: any = {};
    if (validatedData.timestamp)
      updateData.timestamp = new Date(validatedData.timestamp);
    if (validatedData.title !== undefined)
      updateData.title = validatedData.title;
    if (validatedData.content !== undefined)
      updateData.content = validatedData.content;
    if (validatedData.mood !== undefined) updateData.mood = validatedData.mood;
    if (validatedData.topic !== undefined)
      updateData.topic = validatedData.topic;
    if (validatedData.intensity !== undefined)
      updateData.intensity = validatedData.intensity;

    const thought = await thoughtService.updateThought(
      normalizedId,
      updateData
    );
    res.json(thought);

    req.app.locals.io?.emit('thought:updated', thought);
    logger.debug('Broadcasted thought:updated event', { id: thought.id });
  } catch (error) {
    if (error instanceof z.ZodError) {
      const validationError: AppError = new Error('Validation error');
      validationError.statusCode = 400;
      logger.warn('Validation error', { errors: error.errors });
      return next(validationError);
    }
    next(error);
  }
});

router.delete('/:id', async (req: Request, res: Response, next) => {
  try {
    const { id } = req.params;
    const normalizedId = id.toLowerCase();
    logger.debug('DELETE /api/thoughts/:id - Deleting thought', {
      id,
      normalizedId,
    });
    await thoughtService.deleteThought(normalizedId);
    res.status(204).send();

    req.app.locals.io?.emit('thought:deleted', { id });
    logger.debug('Broadcasted thought:deleted event', { id });
  } catch (error) {
    next(error);
  }
});

export default router;
