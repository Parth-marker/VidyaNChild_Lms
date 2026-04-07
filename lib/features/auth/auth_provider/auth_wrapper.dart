import 'package:flutter/material.dart';
import 'package:lms_project/features/auth/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:lms_project/features/student_home/home_menu_page.dart';
import 'package:lms_project/features/teachers/teacher_home_page.dart';
import 'package:lms_project/features/auth/onboarding_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:lms_project/features/auth/auth_provider/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lms_project/theme/app_shell.dart';

//used for changing pages based on user authentication status
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late final Future<bool> _hasSeenOnboarding;

  @override
  void initState() {
    super.initState();
    _hasSeenOnboarding = _loadOnboardingState();
  }

  Future<bool> _loadOnboardingState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(OnboardingPage.seenKey) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    // Use Consumer to ensure proper rebuilds when auth state changes
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return FutureBuilder<bool>(
          future: _hasSeenOnboarding,
          builder: (context, seenSnapshot) {
            if (seenSnapshot.connectionState != ConnectionState.done) {
              return const _AuthLoadingScreen();
            }

            return StreamBuilder<User?>(
              stream: authProvider.authStateChanges,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _AuthLoadingScreen();
                }
                if (snapshot.hasData) {
                  final user = snapshot.data!;
                  return StreamBuilder<DocumentSnapshot>(
                    key: ValueKey('account_type_${user.uid}'),
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .snapshots(),
                    builder: (context, accountTypeSnapshot) {
                      if (accountTypeSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const _AuthLoadingScreen();
                      }

                      if (accountTypeSnapshot.hasError ||
                          !accountTypeSnapshot.hasData) {
                        return const HomeMenuPage();
                      }

                      final doc = accountTypeSnapshot.data!;
                      if (!doc.exists) {
                        return const HomeMenuPage();
                      }

                      final data = doc.data() as Map<String, dynamic>?;
                      final accountType = data?['accountType'] as String?;
                      return accountType == 'teacher'
                          ? const TeacherHomePage()
                          : const HomeMenuPage();
                    },
                  );
                }

                return seenSnapshot.data == true
                    ? const LoginPage()
                    : const OnboardingPage();
              },
            );
          },
        );
      },
    );
  }
}

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const AppPageScaffold(
      title: 'Preparing your workspace',
      subtitle: 'Loading the redesigned learning environment.',
      scrollable: false,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
