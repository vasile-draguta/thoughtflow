import { PrismaClient } from '@prisma/client';
import logger from '../utils/logger';

const prisma = new PrismaClient({
  log: [
    { level: 'error', emit: 'event' },
    { level: 'warn', emit: 'event' },
  ],
});

prisma.$on('error' as never, (e: any) => {
  logger.error('Database error', { error: e });
});

prisma.$on('warn' as never, (e: any) => {
  logger.warn('Database warning', { warning: e });
});

export default prisma;
