import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/profile_screen.dart';
import '../screens/ride_builder/ride_list_screen.dart';
import '../screens/ride_builder/ride_editor_screen.dart';
import '../screens/ride_builder/spotify_export_screen.dart';
import '../screens/instructor_mode/instructor_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final session = Supabase.instance.client.auth.currentSession;
    final isOnLogin = state.matchedLocation == '/login';

    if (session == null && !isOnLogin) return '/login';
    if (session != null && isOnLogin) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const RideListScreen(),
    ),
    GoRoute(
      path: '/ride-editor',
      builder: (context, state) => const RideEditorScreen(),
    ),
    GoRoute(
      path: '/spotify-export',
      builder: (context, state) => const SpotifyExportScreen(),
    ),
    GoRoute(
      path: '/instructor',
      builder: (context, state) => const InstructorScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
