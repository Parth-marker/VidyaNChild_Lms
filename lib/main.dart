import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/auth/auth_provider/auth_provider.dart';
import 'package:lms_project/features/auth/auth_provider/auth_wrapper.dart';
import 'package:lms_project/features/student_home/home_provider.dart';
import 'package:lms_project/features/student_home/search_provider.dart';
import 'package:lms_project/features/teachers/teacher_provider.dart';
import 'package:lms_project/features/teachers/teacher_search_provider.dart';
import 'package:lms_project/features/student_services/gemini_provider.dart';
import 'package:lms_project/features/student_services/student_assignment_provider.dart';
import 'package:lms_project/features/student_services/study_plan_provider.dart';
import 'package:lms_project/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => TeacherProvider()),
        ChangeNotifierProvider(create: (_) => TeacherSearchProvider()),
        ChangeNotifierProvider(create: (_) => GeminiProvider()),
        ChangeNotifierProvider(create: (_) => StudentAssignmentProvider()),
        ChangeNotifierProvider(create: (_) => StudyPlanProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AuthWrapper(),
      ),
    );
  }
}

//obscure text (toggle), provider updates, acct type, sign out f + button, content,
