export default {
  app: {
    name: 'MiniatureLab',
    tagline: 'Personal miniature workshop',
  },
  tabs: {
    explore: 'Explore',
    collection: 'Collection',
    lab: 'Lab',
    paints: 'Paints',
    profile: 'Profile',
  },
  common: {
    comingLater: 'Available in a later phase',
    notConfigured: 'Not configured',
    projects: 'Projects',
    backToCollection: 'Back to Collection',
  },
  explore: {
    title: 'Explore',
    emptyTitle: 'The catalog is not available yet',
    emptyBody:
      'There is still no permitted source to sync miniatures. This screen does not show sample data or an invented catalog.',
  },
  collection: {
    title: 'Collection',
    emptyTitle: 'Your collection is empty',
    emptyBody:
      'When the catalog and your account are configured, your miniatures will appear here. There are no saved instances yet.',
    openProjects: 'View projects',
  },
  projects: {
    title: 'Projects',
    emptyTitle: 'There are no projects',
    emptyBody:
      'Projects, warbands, or armies will be created when the collection is available. This list is empty on purpose.',
  },
  lab: {
    title: 'Lab',
    emptyTitle: 'The lab does not generate schemes yet',
    emptyBody:
      'AI generation requires Supabase and OpenAI configured on the server. This phase does not simulate those responses.',
  },
  paints: {
    title: 'Paints',
    emptyTitle: 'There is no paint catalog',
    emptyBody:
      'No Vallejo, Citadel, or Army Painter catalog has been imported. Invented names, references, or colors are not shown.',
  },
  auth: {
    loginTitle: 'Sign in',
    loginBody:
      'MiniatureLab is a personal app. Only the authorized Google account can sign in. Access opens in the system browser, not in an embedded web view.',
    googleButton: 'Continue with Google',
    callbackTitle: 'Completing sign-in',
    callbackBody: 'We are finishing Google sign-in.',
    callbackError: 'Sign-in could not be completed.',
  },
  profile: {
    title: 'Profile',
    emptyTitle: 'Supabase is not available in this environment',
    emptyBody:
      'Google sign-in and Supabase will be configured in a later phase. There is no simulated session.',
    supabaseMissing: 'Supabase is not configured in this environment. There is no simulated session.',
    supabasePresent: 'Public Supabase variables are present, but authentication is not implemented yet.',
    accountTitle: 'Your account',
    displayName: 'Display name',
    saveProfile: 'Save profile',
    saved: 'Profile saved.',
    signOut: 'Sign out',
    deleteAccount: 'Delete account',
    deleteConfirm:
      'Your profile, private data, and files will be deleted. This action cannot be undone.',
    cancel: 'Cancel',
    language: 'Language',
    spanish: 'Español',
    english: 'English',
  },
} as const;
