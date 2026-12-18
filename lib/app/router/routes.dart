abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const addChildOnboarding = '/onboarding/add-child';

  // Bottom Nav Shell Branches
  static const home = '/home';
  static const calendar = '/calendar';
  static const aiAssistant = '/ai';
  static const activities = '/activities';
  static const community = '/community';

  // Child Hub
  static const childProfile = '/children/:id';
  static const childMilestones = '/children/:id/milestones';
  static const childObservations = '/children/:id/observations';
  static const childProgress = '/children/:id/progress';

  // Activities Hub
  static const articleDetail = '/activities/article/:id';
  static const game = '/activities/game/:gameId';
  static const questionnaire = '/activities/questionnaire';

  // Dev / Debug Gallery
  static const devComponents = '/dev/components';

  // Emergency Intercept Modal (FR-13)
  static const emergency = '/emergency';

  // Specialists Directory & Booking Flow
  static const specialists = '/specialists';
  static const specialistProfile = '/specialists/:id';
  static const bookingSlots = '/specialists/:id/book/slots';
  static const bookingConsent = '/specialists/:id/book/consent';
  static const bookingPayment = '/specialists/:id/book/payment';
  static const bookingConfirmed = '/specialists/:id/book/confirmed';
  static const myBookings = '/me/bookings';

  // Treatment Plans & Invoices
  static const treatmentPlans = '/treatment-plans';
  static const treatmentPlanDetail = '/treatment-plans/:id';
  static const treatmentPlanInvoice = '/treatment-plans/:id/invoice';

  // Privacy & Consent Manager (FR-06, FR-07)
  static const consentManager = '/me/consent';
  static const specialistConsents = '/specialists/consents';

  // Telehealth Consultation (FR-09)
  static const telehealth = '/telehealth/:bookingId';

  // Milestone 5: Marketplace & Orders
  static const marketplace = '/marketplace';
  static const productDetail = '/marketplace/product/:id';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orders = '/me/orders';
  static const myOrders = '/me/orders';
  static const orderDetail = '/me/orders/:id';

  // Milestone 5: Community Hub
  static const communityPost = '/community/post/:id';
  static const communityNew = '/community/new';

  // Milestone 5: Notifications & Profile
  static const notifications = '/notifications';
  static const profile = '/me';
  static const childrenNew = '/children/new';
}
