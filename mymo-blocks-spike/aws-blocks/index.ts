/**
 * Backend — aws-blocks/index.ts
 *
 * Local Mymo-style moments backend.
 */
import {
  ApiNamespace,
  Scope,
  AuthBasic,
  DistributedTable,
  Realtime,
} from '@aws-blocks/blocks';
import { z } from 'zod';

const scope = new Scope('mymo');

// ─── Auth ────────────────────────────────────────────────────────────────────

const auth = new AuthBasic(scope, 'auth', {
  passwordPolicy: { minLength: 8 },
  crossDomain: process.env.BLOCKS_SANDBOX === 'true',
});

export const authApi = auth.createApi();

// ─── Data ────────────────────────────────────────────────────────────────────

const momentSchema = z.object({
  userId: z.string(), // partition key, per-user isolation
  momentId: z.string(), // sort key, unique within user

  prompt: z.string(),
  caption: z.string(),

  momentType: z.enum(['photo', 'text']),

  // Editable text-moment metadata. Optional because photo moments do not need it.
  textMomentText: z.string().optional(),
  textMomentBackgroundId: z.string().optional(),
  textMomentFontId: z.string().optional(),
  textMomentFontSize: z.number().optional(),
  textMomentAlign: z.enum(['left', 'center', 'right']).optional(),
  textMomentStickers: z.array(z.string()).optional(),

  version: z.number(),
  createdAt: z.number(),
  updatedAt: z.number(),
});

type Moment = z.infer<typeof momentSchema>;

const moments = new DistributedTable(scope, 'moments', {
  schema: momentSchema,
  key: {
    partitionKey: 'userId',
    sortKey: 'momentId',
  },
  indexes: {
    byCreatedDate: {
      partitionKey: 'userId',
      sortKey: 'createdAt',
    },
  },
});

// ─── Realtime ────────────────────────────────────────────────────────────────

const rt = new Realtime(scope, 'live', {
  namespaces: {
    moments: Realtime.namespace(
      z.object({
        action: z.enum(['created', 'updated', 'deleted']),
        momentId: z.string(),
      }),
    ),
  },
});

// ─── Helpers ─────────────────────────────────────────────────────────────────

function createMomentId() {
  return `${Date.now().toString(36)}-${Math.random()
    .toString(36)
    .slice(2, 8)}`;
}

function sortNewestFirst(items: Moment[]) {
  return [...items].sort((first, second) => {
    return second.createdAt - first.createdAt;
  });
}

// ─── API ─────────────────────────────────────────────────────────────────────

export const api = new ApiNamespace(scope, 'api', (context) => ({
  async subscribeMoments() {
    const user = await auth.requireAuth(context);
    return rt.getChannel('moments', user.username);
  },

  async createMoment(input: {
    prompt: string;
    caption?: string;
    momentType?: 'photo' | 'text';
    textMomentText?: string;
    textMomentBackgroundId?: string;
    textMomentFontId?: string;
    textMomentFontSize?: number;
    textMomentAlign?: 'left' | 'center' | 'right';
    textMomentStickers?: string[];
  }) {
    const user = await auth.requireAuth(context);

    const now = Date.now();
    const momentId = createMomentId();

    const moment: Moment = {
      userId: user.username,
      momentId,
      prompt: input.prompt,
      caption: input.caption ?? '',
      momentType: input.momentType ?? 'photo',

      textMomentText: input.textMomentText,
      textMomentBackgroundId: input.textMomentBackgroundId,
      textMomentFontId: input.textMomentFontId,
      textMomentFontSize: input.textMomentFontSize,
      textMomentAlign: input.textMomentAlign,
      textMomentStickers: input.textMomentStickers ?? [],

      version: 1,
      createdAt: now,
      updatedAt: now,
    };

    await moments.put(moment);

    await rt.publish('moments', user.username, {
      action: 'created' as const,
      momentId,
    });

    return moment;
  },

  async listMoments() {
    const user = await auth.requireAuth(context);

    const items = await Array.fromAsync(
      moments.query({
        index: 'byCreatedDate',
        where: {
          userId: {
            equals: user.username,
          },
        },
      }),
    );

    return sortNewestFirst(items);
  },

  async updateCaption(
    momentId: string,
    caption: string,
    expectedVersion?: number,
  ) {
    const user = await auth.requireAuth(context);

    const moment = await moments.get({
      userId: user.username,
      momentId,
    });

    if (!moment) {
      throw new Error('Moment not found');
    }

    if (
      expectedVersion !== undefined &&
      moment.version !== expectedVersion
    ) {
      throw new Error('Moment has changed. Please refresh and try again.');
    }

    const updatedMoment: Moment = {
      ...moment,
      caption,
      version: moment.version + 1,
      updatedAt: Date.now(),
    };

    await moments.put(updatedMoment, {
      ifFieldEquals: {
        version: moment.version,
      },
    });

    await rt.publish('moments', user.username, {
      action: 'updated' as const,
      momentId,
    });

    return updatedMoment;
  },

  async updateTextMoment(
    momentId: string,
    input: {
      textMomentText: string;
      textMomentBackgroundId: string;
      textMomentFontId: string;
      textMomentFontSize: number;
      textMomentAlign: 'left' | 'center' | 'right';
      textMomentStickers?: string[];
    },
    expectedVersion?: number,
  ) {
    const user = await auth.requireAuth(context);

    const moment = await moments.get({
      userId: user.username,
      momentId,
    });

    if (!moment) {
      throw new Error('Moment not found');
    }

    if (moment.momentType !== 'text') {
      throw new Error('Only text moments can be edited this way.');
    }

    if (
      expectedVersion !== undefined &&
      moment.version !== expectedVersion
    ) {
      throw new Error('Moment has changed. Please refresh and try again.');
    }

    const updatedMoment: Moment = {
      ...moment,
      caption: '',
      textMomentText: input.textMomentText,
      textMomentBackgroundId: input.textMomentBackgroundId,
      textMomentFontId: input.textMomentFontId,
      textMomentFontSize: input.textMomentFontSize,
      textMomentAlign: input.textMomentAlign,
      textMomentStickers: input.textMomentStickers ?? [],
      version: moment.version + 1,
      updatedAt: Date.now(),
    };

    await moments.put(updatedMoment, {
      ifFieldEquals: {
        version: moment.version,
      },
    });

    await rt.publish('moments', user.username, {
      action: 'updated' as const,
      momentId,
    });

    return updatedMoment;
  },

  async deleteMoment(momentId: string) {
    const user = await auth.requireAuth(context);

    await moments.delete({
      userId: user.username,
      momentId,
    });

    await rt.publish('moments', user.username, {
      action: 'deleted' as const,
      momentId,
    });

    return { success: true };
  },
}));