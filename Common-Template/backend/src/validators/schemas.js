import { z } from 'zod';

import {
  ASSESSMENT_TOPICS,
  FEEDBACK_CATEGORIES,
  FEEDBACK_STATUSES,
  MODULE_IDS,
  ROLE_VALUES,
} from '../constants.js';

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const ID_REGEX = /^[A-Za-z0-9._:-]+$/;
const DATE_KEY_REGEX = /^\d{4}-\d{2}-\d{2}$/;

export const emailField = z
  .string()
  .trim()
  .toLowerCase()
  .min(1, 'Email is required.')
  .max(254, 'Email is too long.')
  .regex(EMAIL_REGEX, 'Email address is invalid.');

const passwordField = z
  .string()
  .min(1, 'Password is required.')
  .max(256, 'Password is too long.');

const identifier = z
  .string()
  .trim()
  .min(1, 'Identifier is required.')
  .max(120, 'Identifier is too long.')
  .regex(ID_REGEX, 'Identifier contains unsupported characters.');

const isoDateString = z
  .string()
  .max(40)
  .refine((value) => !Number.isNaN(Date.parse(value)), {
    message: 'Must be an ISO-8601 date string.',
  });

export const objectIdParam = z.object({
  id: z
    .string()
    .regex(/^[a-f\d]{24}$/i, 'Invalid resource identifier.'),
});

// ---------------------------------------------------------------------------
// Auth
// ---------------------------------------------------------------------------

export const registerBody = z.strictObject({
  email: z.string().max(254),
  password: z.string().max(256),
  confirmPassword: z.string().max(256).optional(),
});

export const loginBody = z.strictObject({
  email: z.string().max(254),
  password: z.string().max(256),
});

export const refreshBody = z.strictObject({
  refreshToken: z.string().min(10).max(512),
});

export const logoutBody = z
  .strictObject({
    refreshToken: z.string().min(10).max(512).optional(),
  })
  .optional();

export const changePasswordBody = z.strictObject({
  currentPassword: z.string().max(256),
  newPassword: z.string().max(256),
  confirmNewPassword: z.string().max(256),
});

export const resetPasswordBody = z.strictObject({
  email: z.string().max(254),
  recoveryCode: z.string().min(1).max(64),
  newPassword: z.string().max(256),
  confirmNewPassword: z.string().max(256),
});

// ---------------------------------------------------------------------------
// Users (admin)
// ---------------------------------------------------------------------------

export const updateRoleBody = z.strictObject({
  role: z.enum(ROLE_VALUES),
});

// ---------------------------------------------------------------------------
// Content (singleton document shared by all clients)
// ---------------------------------------------------------------------------

const localizedText = z.strictObject({
  en: z.string().max(20_000),
  ta: z.string().max(20_000),
});

const localizedTextRequired = localizedText.refine(
  (value) => value.en.trim().length > 0 || value.ta.trim().length > 0,
  { message: 'At least one language must be provided.' },
);

const lessonSection = z.strictObject({
  heading: localizedTextRequired,
  paragraphs: z.array(localizedTextRequired).min(1).max(200),
});

const lesson = z.strictObject({
  id: identifier,
  title: localizedTextRequired,
  summary: localizedTextRequired,
  minutes: z.number().int().min(1).max(600),
  sections: z.array(lessonSection).min(1).max(200),
  takeaways: z.array(localizedTextRequired).max(200),
  example: localizedTextRequired.nullable().optional(),
});

const learningModule = z.strictObject({
  id: z.enum(MODULE_IDS),
  topic: z.enum(ASSESSMENT_TOPICS).nullable(),
  title: localizedTextRequired,
  description: localizedTextRequired,
  lessons: z.array(lesson).max(500),
});

const quizQuestion = z
  .strictObject({
    id: identifier,
    prompt: localizedTextRequired,
    options: z.array(localizedTextRequired).min(2).max(8),
    correctIndex: z.number().int().min(0),
    explanation: localizedTextRequired,
  })
  .refine((question) => question.correctIndex < question.options.length, {
    message: 'correctIndex must point to an existing option.',
    path: ['correctIndex'],
  });

const quiz = z.strictObject({
  id: identifier,
  moduleId: z.enum(MODULE_IDS),
  title: localizedTextRequired,
  description: localizedTextRequired,
  questions: z.array(quizQuestion).max(500),
});

export const contentBody = z
  .strictObject({
    modules: z.array(learningModule).min(1).max(50),
    quizzes: z.array(quiz).max(200),
  })
  .superRefine((value, ctx) => {
    const moduleIds = value.modules.map((module) => module.id);
    const uniqueModules = new Set(moduleIds);
    if (
      uniqueModules.size !== MODULE_IDS.length ||
      !MODULE_IDS.every((id) => uniqueModules.has(id))
    ) {
      ctx.addIssue({
        code: 'custom',
        path: ['modules'],
        message: 'Content must include each of the six learning modules exactly once.',
      });
    }

    const lessonIds = new Set();
    for (const module of value.modules) {
      for (const item of module.lessons) {
        if (lessonIds.has(item.id)) {
          ctx.addIssue({
            code: 'custom',
            path: ['modules'],
            message: `Duplicate lesson id: ${item.id}`,
          });
        }
        lessonIds.add(item.id);
      }
    }

    const quizIds = new Set();
    const questionIds = new Set();
    for (const item of value.quizzes) {
      if (quizIds.has(item.id)) {
        ctx.addIssue({
          code: 'custom',
          path: ['quizzes'],
          message: `Duplicate quiz id: ${item.id}`,
        });
      }
      quizIds.add(item.id);
      for (const question of item.questions) {
        if (questionIds.has(question.id)) {
          ctx.addIssue({
            code: 'custom',
            path: ['quizzes'],
            message: `Duplicate question id: ${question.id}`,
          });
        }
        questionIds.add(question.id);
      }
    }
  });

// ---------------------------------------------------------------------------
// Feedback
// ---------------------------------------------------------------------------

export const createFeedbackBody = z.strictObject({
  category: z.enum(FEEDBACK_CATEGORIES),
  message: z
    .string()
    .trim()
    .min(1, 'Message is required.')
    .max(800, 'Message must be 800 characters or fewer.'),
});

export const listFeedbackQuery = z.strictObject({
  status: z.enum(FEEDBACK_STATUSES).optional(),
  category: z.enum(FEEDBACK_CATEGORIES).optional(),
});

export const updateFeedbackBody = z
  .strictObject({
    status: z.enum(FEEDBACK_STATUSES).optional(),
    adminNote: z.string().trim().max(1000).nullable().optional(),
  })
  .refine(
    (value) =>
      value.status !== undefined ||
      Object.prototype.hasOwnProperty.call(value, 'adminNote'),
    { message: 'Provide a status or an adminNote to update.' },
  );

// ---------------------------------------------------------------------------
// Learner data stored per account
// ---------------------------------------------------------------------------

function lessonIdMap(value) {
  return z.record(identifier, value);
}

export const libraryBody = z.strictObject({
  bookmarks: z.array(identifier).max(5000),
  offline: z.array(identifier).max(5000),
  readingProgress: lessonIdMap(z.number().finite().min(0).max(1)),
  lastOpened: lessonIdMap(isoDateString),
  lastReadLessonId: identifier.nullable().optional(),
});

export const progressBody = z.strictObject({
  completedTopics: z.array(z.enum(ASSESSMENT_TOPICS)).max(20),
  completedLessons: z.array(identifier).max(5000),
  completedLessonDates: lessonIdMap(isoDateString),
  activeDates: z.array(z.string().regex(DATE_KEY_REGEX)).max(730),
});

export const emptyBody = z.strictObject({});
