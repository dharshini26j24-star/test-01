/**
 * Converts database documents into API-safe shapes. Password hashes, recovery
 * hashes and token hashes must never be included here.
 */

export function publicUser(user) {
  return {
    id: user._id.toString(),
    email: user.email,
    role: user.role,
    createdAt: toIso(user.createdAt),
  };
}

export function serializeFeedback(doc) {
  return {
    id: doc._id.toString(),
    category: doc.category,
    message: doc.message,
    createdAt: toIso(doc.createdAt),
    authorEmail: doc.authorEmail ?? null,
    status: doc.status,
    adminNote: doc.adminNote ?? null,
  };
}

export function serializeContent(doc) {
  if (!doc) {
    return {
      customized: false,
      modules: [],
      quizzes: [],
      updatedAt: null,
    };
  }
  return {
    customized: true,
    modules: doc.modules ?? [],
    quizzes: doc.quizzes ?? [],
    updatedAt: toIso(doc.updatedAt),
  };
}

export function serializeLibrary(doc) {
  if (!doc) {
    return {
      bookmarks: [],
      offline: [],
      readingProgress: {},
      lastOpened: {},
      lastReadLessonId: null,
      updatedAt: null,
    };
  }
  return {
    bookmarks: doc.bookmarks ?? [],
    offline: doc.offline ?? [],
    readingProgress: doc.readingProgress ?? {},
    lastOpened: doc.lastOpened ?? {},
    lastReadLessonId: doc.lastReadLessonId ?? null,
    updatedAt: toIso(doc.updatedAt),
  };
}

export function serializeProgress(doc) {
  if (!doc) {
    return {
      completedTopics: [],
      completedLessons: [],
      completedLessonDates: {},
      activeDates: [],
      updatedAt: null,
    };
  }
  return {
    completedTopics: doc.completedTopics ?? [],
    completedLessons: doc.completedLessons ?? [],
    completedLessonDates: doc.completedLessonDates ?? {},
    activeDates: doc.activeDates ?? [],
    updatedAt: toIso(doc.updatedAt),
  };
}

function toIso(value) {
  if (value instanceof Date) return value.toISOString();
  if (typeof value === 'string') return value;
  return null;
}
