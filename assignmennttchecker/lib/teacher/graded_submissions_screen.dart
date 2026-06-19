import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

class GradedSubmissionsScreen extends StatefulWidget {
  const GradedSubmissionsScreen({super.key});

  @override
  State<GradedSubmissionsScreen> createState() =>
      _GradedSubmissionsScreenState();
}

class _GradedSubmissionsScreenState extends State<GradedSubmissionsScreen> {
  List<dynamic> _submissions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGradedSubmissions();
  }

  Future<void> _fetchGradedSubmissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}get_graded_submissions.php'),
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
            content: Text('Failed to load graded submissions'),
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

  Future<void> _viewGradedSubmissionDetails(
    Map<String, dynamic> submission,
  ) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            GradedSubmissionDetailScreen(submission: submission),
      ),
    );
  }

  String _getGradeLabel(int score) {
    if (score >= 90) return 'A+';
    if (score >= 80) return 'A';
    if (score >= 70) return 'B';
    if (score >= 60) return 'C';
    if (score >= 50) return 'D';
    return 'F';
  }

  Color _getGradeColor(int score) {
    if (score >= 80) return ColorThem.successColor;
    if (score >= 60) return const Color(0xFF8B5CF6);
    if (score >= 40) return ColorThem.warningColor;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'Graded Submissions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchGradedSubmissions,
          ),
        ],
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
                        Icons.grading_rounded,
                        size: 64,
                        color: ColorThem.textLightColor,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No graded submissions',
                        style: TextStyle(
                          fontSize: 16,
                          color: ColorThem.textLightColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Graded assignments will appear here',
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
                    final score = submission['total_score'] ?? 0;
                    final grade = _getGradeLabel(score);
                    final gradeColor = _getGradeColor(score);

                    return GestureDetector(
                      onTap: () => _viewGradedSubmissionDetails(submission),
                      child: Container(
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
                              color: gradeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                grade,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: gradeColor,
                                ),
                              ),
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
                                'Student: ${submission['student_name']} (${submission['student_id']})',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: ColorThem.textLightColor,
                                ),
                              ),
                              Text(
                                'Score: $score/100',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: gradeColor,
                                ),
                              ),
                              Text(
                                'Graded on: ${submission['submitted_at']}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: ColorThem.textLightColor,
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: ColorThem.textLightColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class GradedSubmissionDetailScreen extends StatelessWidget {
  final Map<String, dynamic> submission;

  const GradedSubmissionDetailScreen({super.key, required this.submission});

  @override
  Widget build(BuildContext context) {
    final score = submission['total_score'] ?? 0;

    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'Graded Submission Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Info Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.person_rounded, color: ColorThem.primaryColor),
                      SizedBox(width: 8),
                      Text(
                        'Student Information',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorThem.textDarkColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Name: ${submission['student_name']}',
                    style: const TextStyle(color: ColorThem.textDarkColor),
                  ),
                  Text(
                    'ID: ${submission['student_id']}',
                    style: const TextStyle(color: ColorThem.textLightColor),
                  ),
                  Text(
                    'Assignment: ${submission['assignment_title']}',
                    style: const TextStyle(color: ColorThem.textLightColor),
                  ),
                  Text(
                    'Submitted: ${submission['submitted_at']}',
                    style: const TextStyle(color: ColorThem.textLightColor),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Final Result Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.assignment_turned_in_rounded,
                        color: ColorThem.successColor,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Final Result',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorThem.textDarkColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ColorThem.successColor,
                              width: 3,
                            ),
                          ),
                          child: CircleAvatar(
                            backgroundColor: ColorThem.successColor.withOpacity(
                              0.1,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$score',
                                  style: const TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.bold,
                                    color: ColorThem.successColor,
                                  ),
                                ),
                                const Text(
                                  '/100',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: ColorThem.textLightColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: score >= 60
                                ? ColorThem.successColor.withOpacity(0.1)
                                : ColorThem.warningColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            score >= 60 ? 'PASSED' : 'FAILED',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: score >= 60
                                  ? ColorThem.successColor
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // AI Analysis Results Card
            if (submission['grammar_score'] != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.analytics_rounded,
                          color: ColorThem.primaryColor,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'AI Analysis Results',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorThem.textDarkColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildScoreRow(
                      'Grammar Score',
                      submission['grammar_score'] ?? 0,
                    ),
                    const SizedBox(height: 8),
                    _buildScoreRow(
                      'Relevance Score',
                      submission['relevance_score'] ?? 0,
                    ),
                    const SizedBox(height: 8),
                    _buildScoreRow(
                      'Correctness Score',
                      submission['correctness_score'] ?? 0,
                    ),
                    const SizedBox(height: 8),
                    _buildScoreRow(
                      'Structure Score',
                      submission['structure_score'] ?? 0,
                    ),
                    const SizedBox(height: 16),
                    if (submission['overall_feedback'] != null &&
                        submission['overall_feedback'].isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ColorThem.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AI Feedback:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: ColorThem.textDarkColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              submission['overall_feedback'],
                              style: const TextStyle(
                                color: ColorThem.textLightColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Teacher Remarks Card
            if (submission['teacher_remarks'] != null &&
                submission['teacher_remarks'].isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.comment_rounded,
                          color: ColorThem.primaryColor,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Teacher Remarks',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorThem.textDarkColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ColorThem.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        submission['teacher_remarks'],
                        style: const TextStyle(
                          color: ColorThem.textDarkColor,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, int score) {
    Color scoreColor;
    if (score >= 70) {
      scoreColor = ColorThem.successColor;
    } else if (score >= 50) {
      scoreColor = const Color(0xFF8B5CF6);
    } else {
      scoreColor = Colors.red;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: ColorThem.textDarkColor)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: scoreColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$score/100',
            style: TextStyle(fontWeight: FontWeight.bold, color: scoreColor),
          ),
        ),
      ],
    );
  }
}
