import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/student/student_login_screen.dart';
import 'package:assignmennttchecker/teacher/teacher_login_screen.dart';
import 'package:flutter/material.dart';


class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Select Your Role',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TeacherLoginScreen(),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: ColorThem.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: ColorThem.primaryColor,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Teacher',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ColorThem.textDarkColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Login as teacher to manage assignments, students, and results',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ColorThem.textLightColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StudentLoginScreen(),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: ColorThem.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.group_rounded,
                      size: 48,
                      color: ColorThem.primaryColor,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Student',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ColorThem.textDarkColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Login as student to submit assignments and view results',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ColorThem.textLightColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
