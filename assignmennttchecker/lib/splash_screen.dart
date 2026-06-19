import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/role_selection_screen.dart';
import 'package:assignmennttchecker/student/student_dashboard_screen.dart';
import 'package:assignmennttchecker/teacher/teacher_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class AssignmentSplashScreen extends StatefulWidget {
  const AssignmentSplashScreen({super.key});

  @override
  State<AssignmentSplashScreen> createState() => _AssignmentSplashScreenState();
}

class _AssignmentSplashScreenState extends State<AssignmentSplashScreen> {
  @override
  void initState() {
    super.initState();
    _goToNext();
  }

  void _goToNext() async {
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final userType = prefs.getString('user_type');

    if (!mounted) return;

    if (isLoggedIn && userType == 'teacher') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TeacherDashboardScreen()),
      );
    } else if (isLoggedIn && userType == 'student') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const StudentDashboardScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: ColorThem.primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Assignment Checker',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: ColorThem.textDarkColor,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Teacher & Student Portal',
              style: TextStyle(fontSize: 14, color: ColorThem.textLightColor),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(ColorThem.primaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
