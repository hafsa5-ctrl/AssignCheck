import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:assignmennttchecker/student/student_result_screen.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StudentSubmissionsScreen extends StatefulWidget {
  const StudentSubmissionsScreen({super.key});

  @override
  State<StudentSubmissionsScreen> createState() =>
      _StudentSubmissionsScreenState();
}

class _StudentSubmissionsScreenState extends State<StudentSubmissionsScreen> {
  List<dynamic> _submissions = [];
  bool _isLoading = true;
  String _studentId = '';

  @override
  void initState() {
    super.initState();
    _loadStudentId();
  }

  Future<void> _loadStudentId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentId = prefs.getString('student_id') ?? '';
    });
    await _fetchSubmissions();
  }

  Future<void> _fetchSubmissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}student_submissions.php'),
        body: {'student_id': _studentId},
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          _submissions = data['submissions'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load submissions'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'My Submissions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorThem.primaryColor,
                ),
              ),
            )
          : _submissions.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 64,
                        color: ColorThem.textLightColor,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No submissions yet',
                        style: TextStyle(
                          fontSize: 16,
                          color: ColorThem.textLightColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Your submitted assignments will appear here',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorThem.textLightColor,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _submissions.length,
                  itemBuilder: (context, index) {
                    final submission = _submissions[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: ColorThem.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: submission['result_declared'] == 1
                                ? ColorThem.successColor.withOpacity(0.1)
                                : ColorThem.warningColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            submission['result_declared'] == 1
                                ? Icons.grade_rounded
                                : Icons.pending_rounded,
                            color: submission['result_declared'] == 1
                                ? ColorThem.successColor
                                : ColorThem.warningColor,
                            size: 28,
                          ),
                        ),
                        title: Text(
                          submission['assignment_title'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: ColorThem.textDarkColor,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              'Submitted: ${submission['submitted_at']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: ColorThem.textLightColor,
                              ),
                            ),
                            if (submission['total_score'] != null &&
                                submission['total_score'] > 0)
                              Text(
                                'Score: ${submission['total_score']}/100',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: submission['result_declared'] == 1
                                      ? ColorThem.successColor
                                      : ColorThem.textLightColor,
                                ),
                              ),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(
                            submission['result_declared'] == 1
                                ? 'Result Declared'
                                : 'Pending',
                            style: TextStyle(
                              fontSize: 11,
                              color: submission['result_declared'] == 1
                                  ? Colors.white
                                  : ColorThem.warningColor,
                            ),
                          ),
                          backgroundColor: submission['result_declared'] == 1
                              ? ColorThem.successColor
                              : ColorThem.warningColor.withOpacity(0.1),
                        ),
                        onTap: () {
                          if (submission['result_declared'] == 1) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentResultDetailScreen(
                                  submission: submission,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
