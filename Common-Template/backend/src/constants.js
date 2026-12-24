export const COLLECTIONS = Object.freeze({
  users: 'users',
  refreshTokens: 'refresh_tokens',
  content: 'content',
  feedback: 'feedback',
  libraries: 'libraries',
  progress: 'progress',
});

export const CONTENT_DOC_ID = 'published';

export const ROLES = Object.freeze({ learner: 'learner', admin: 'admin' });
export const ROLE_VALUES = Object.freeze([ROLES.learner, ROLES.admin]);

/** Must stay in sync with `LearningModuleId` in the Flutter app. */
export const MODULE_IDS = Object.freeze([
  'copyrightBasics',
  'fairUse',
  'creativeCommons',
  'attribution',
  'publicDomain',
  'sharingYourWork',
]);

/** Must stay in sync with `AssessmentTopic` in the Flutter app. */
export const ASSESSMENT_TOPICS = Object.freeze([
  'copyrightBasics',
  'fairUse',
  'creativeCommons',
  'attribution',
  'publicDomain',
]);

/** Must stay in sync with `FeedbackCategory` in the Flutter app. */
export const FEEDBACK_CATEGORIES = Object.freeze([
  'general',
  'content',
  'bug',
  'feature',
]);

/** Must stay in sync with `FeedbackStatus` in the Flutter app. */
export const FEEDBACK_STATUSES = Object.freeze([
  'newFeedback',
  'reviewing',
  'resolved',
]);
