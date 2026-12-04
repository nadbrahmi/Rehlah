import '../config/env.dart';
import 'package:go_router/go_router.dart';
import '../../features/welcome/presentation/screens/welcome_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/checkin/presentation/screens/checkin_sliders_screen.dart';
import '../../features/checkin/presentation/screens/checkin_success_screen.dart';
import '../../features/ai_chat/presentation/screens/ai_chat_screen.dart';
import '../../features/my_health/presentation/screens/my_health_journey_screen.dart';
import '../../features/my_health/presentation/screens/my_health_expect_screen.dart';
import '../../features/care/hub/presentation/screens/care_hub_screen.dart';
import '../../features/care/hub/presentation/screens/checkin_history_screen.dart';
import '../../features/care/labs/presentation/screens/lab_results_screen.dart';
import '../../features/care/medications/presentation/screens/medications_screen.dart';
import '../../features/care/appointments/presentation/screens/appointments_screen.dart';
import '../../features/care/appointments/presentation/screens/prep_report_screen.dart';
import '../../features/connect/presentation/screens/connect_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/monitoring/presentation/screens/cycle_tracker_screen.dart';
import '../../features/care/hub/presentation/screens/chemo_cycle_tracker_screen.dart';
import '../../features/caregiver/presentation/screens/caregiver_home_screen.dart';
import '../../features/vitals/presentation/screens/vitals_screen.dart';
import '../../features/vitals/presentation/screens/vitals_history_screen.dart';
import '../../features/journey/presentation/screens/guide_video_screen.dart';
import '../../features/journey/presentation/screens/what_to_do_now_screen.dart';
import '../../features/journey/presentation/screens/surgery_guide_screen.dart';
import '../../features/journey/presentation/screens/specialist_directory_screen.dart';
import '../../features/journey/presentation/screens/follow_up_calendar_screen.dart';
import '../../features/journey/presentation/screens/tell_more_screen.dart';
import '../../features/journey/presentation/screens/what_matters_screen.dart';
import '../../features/journey/presentation/screens/my_summary_screen.dart';
import '../../features/journey/presentation/screens/support_screen.dart';
import '../content/journey_matcher.dart';
import 'shell_screen.dart';
import 'user_session.dart';

final appRouter = GoRouter(
  initialLocation: '/welcome',
  redirect: (context, state) {
    if (state.matchedLocation == '/welcome' &&
        UserSession().supabasePatientId != null) {
      return '/';
    }
    if (Env.betaLean) {
      const out = ['/connect', '/ai-chat', '/vitals', '/care/labs',
          '/care/cycle-tracker', '/monitoring/cycle-tracker', '/caregiver'];
      final loc = state.matchedLocation;
      if (out.any((p) => loc == p || loc.startsWith('$p/'))) return '/';
    }
    // Chemotherapy-only pages are not part of the surgery journey.
    if (UserSession().surgeryJourneyActive) {
      switch (state.matchedLocation) {
        case '/care/appointments/prep':
          return '/journey/summary';
        case '/my-health/expect':
        case '/care/cycle-tracker':
          return '/my-health/journey';
      }
    }
    return null;
  },
  routes: [
    GoRoute(path: '/welcome',    builder: (c, s) => const WelcomeScreen()),
    GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
    // FIX: both routes use CheckInScreen (CheckInSlidersScreen is a typedef)
    GoRoute(path: '/checkin',         builder: (c, s) => const CheckInScreen()),
    GoRoute(path: '/checkin/sliders', builder: (c, s) => const CheckInScreen()),
    GoRoute(path: '/checkin/success', builder: (c, s) => const CheckInSuccessScreen()),
    GoRoute(path: '/ai-chat',         builder: (c, s) => const AiChatScreen()),
    GoRoute(path: '/care/labs',         builder: (c, s) => const LabResultsScreen()),
    GoRoute(path: '/care/labs/history', builder: (c, s) => const LabHistoryScreen()),
    GoRoute(path: '/care/labs/add',     builder: (c, s) => const AddLabScreen()),
    GoRoute(path: '/care/checkin-history', builder: (c, s) => const CheckInHistoryScreen()),
    GoRoute(path: '/care/medications',  builder: (c, s) => const MedicationsScreen()),
    GoRoute(path: '/care/appointments',      builder: (c, s) => const AppointmentsScreen()),
    GoRoute(path: '/care/appointments/prep', builder: (c, s) => const PrepReportScreen()),
    GoRoute(path: '/monitoring/cycle-tracker', builder: (c, s) => const CycleTrackerScreen()),
    GoRoute(path: '/care/cycle-tracker',       builder: (c, s) => const ChemoCycleTrackerScreen()),
    GoRoute(path: '/caregiver', builder: (c, s) => const CaregiverHomeScreen()),
    GoRoute(path: '/vitals',          builder: (c, s) => const VitalsScreen()),
    GoRoute(path: '/vitals/history',  builder: (c, s) => const VitalsHistoryScreen()),
    GoRoute(path: '/profile/privacy', builder: (c, s) => const PrivacyScreen()),
    // Additions for breast cancer patients in an early phase (draft content).
    GoRoute(path: '/journey/tell-more',     builder: (c, s) => const TellMoreScreen()),
    GoRoute(path: '/journey/confirm',       builder: (c, s) => ConfirmJourneyScreen(match: s.extra as JourneyMatch)),
    GoRoute(path: '/journey/what-matters',  builder: (c, s) => const WhatMattersScreen()),
    GoRoute(path: '/journey/summary',       builder: (c, s) => const MySummaryScreen()),
    GoRoute(path: '/journey/support',       builder: (c, s) => const SupportScreen()),
    GoRoute(path: '/what-to-do-now', builder: (c, s) => const WhatToDoNowScreen()),
    GoRoute(path: '/journey/video/:id', builder: (c, s) => GuideVideoScreen(id: s.pathParameters['id']!)),
    GoRoute(path: '/journey/surgery-guide', builder: (c, s) => const SurgeryGuideScreen()),
    GoRoute(path: '/journey/specialists',   builder: (c, s) => const SpecialistDirectoryScreen()),
    GoRoute(path: '/journey/follow-up',     builder: (c, s) => const FollowUpCalendarScreen()),
    ShellRoute(
      builder: (context, state, child) => ShellScreen(child: child),
      routes: [
        GoRoute(path: '/',                  builder: (c, s) => const HomeScreen()),
        GoRoute(path: '/my-health/journey', builder: (c, s) => const MyHealthJourneyScreen()),
        GoRoute(path: '/my-health/expect',  builder: (c, s) => const MyHealthExpectScreen()),
        GoRoute(path: '/care',              builder: (c, s) => const CareHubScreen()),
        GoRoute(path: '/connect',           builder: (c, s) => const ConnectScreen()),
        GoRoute(path: '/profile',           builder: (c, s) => const ProfileScreen()),
      ],
    ),
  ],
);