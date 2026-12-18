abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const addChildOnboarding = '/onboarding/add-child';

  // Bottom Nav Shell Branches
  static const home = '/home';
  static const milestones = '/milestones';
  static const calendar = '/calendar';
  static const aiAssistant = '/ai';

  // Child Hub
  static const childProfile = '/children/:id';
  static const childMilestones = '/children/:id/milestones';
  static const childObservations = '/children/:id/observations';
  static const childrenNew = '/children/new';

  // Emergency Intercept Modal (FR-13)
  static const emergency = '/emergency';

  // Profile
  static const profile = '/me';
}
