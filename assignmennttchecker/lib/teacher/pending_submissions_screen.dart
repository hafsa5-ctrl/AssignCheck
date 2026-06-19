import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

class PendingSubmissionsScreen extends StatefulWidget {
  const PendingSubmissionsScreen({super.key});

  @override
  State<PendingSubmissionsScreen> createState() =>
      _PendingSubmissionsScreenState();
}

class _PendingSubmissionsScreenState extends State<PendingSubmissionsScreen> {
  List<dynamic> _submissions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPendingSubmissions();
  }

  Future<void> _fetchPendingSubmissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}get_pending_submissions.php'),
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

  Future<void> _viewSubmissionDetails(Map<String, dynamic> submission) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubmissionDetailScreen(submission: submission),
      ),
    ).then((_) => _fetchPendingSubmissions());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'Pending Submissions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchPendingSubmissions,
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
                        Icons.check_circle_rounded,
                        size: 64,
                        color: ColorThem.successColor,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No pending submissions',
                        style: TextStyle(
                          fontSize: 16,
                          color: ColorThem.textLightColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'All assignments have been reviewed',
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
                    return GestureDetector(
                      onTap: () => _viewSubmissionDetails(submission),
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
                              color: ColorThem.warningColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.pending_rounded,
                              color: ColorThem.warningColor,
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
                                'Student: ${submission['student_name']} (${submission['student_id']})',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: ColorThem.textLightColor,
                                ),
                              ),
                              Text(
                                'Submitted: ${submission['submitted_at']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: ColorThem.textLightColor,
                                ),
                              ),
                              if (submission['total_score'] != null &&
                                  submission['total_score'] > 0)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        ColorThem.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'AI Score: ${submission['total_score']}/100',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: ColorThem.primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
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

class SubmissionDetailScreen extends StatefulWidget {
  final Map<String, dynamic> submission;

  const SubmissionDetailScreen({super.key, required this.submission});

  @override
  State<SubmissionDetailScreen> createState() => _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends State<SubmissionDetailScreen> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isProcessing = false;

  Future<void> _addRemarksAndDeclareResult() async {
    final remarks = _remarksController.text.trim();

    if (remarks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter remarks'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}declare_result.php'),
        body: {
          'submission_id': widget.submission['id'].toString(),
          'teacher_remarks': remarks,
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Result declared successfully!'),
            backgroundColor: ColorThem.successColor,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Failed to declare result'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final submission = widget.submission;

    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'Submission Details',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isProcessing
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorThem.primaryColor,
                ),
              ),
            )
          : SingleChildScrollView(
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
                            Icon(
                              Icons.person_rounded,
                              color: ColorThem.primaryColor,
                            ),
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
                          style: const TextStyle(
                            color: ColorThem.textDarkColor,
                          ),
                        ),
                        Text(
                          'ID: ${submission['student_id']}',
                          style: const TextStyle(
                            color: ColorThem.textLightColor,
                          ),
                        ),
                        Text(
                          'Assignment: ${submission['assignment_title']}',
                          style: const TextStyle(
                            color: ColorThem.textLightColor,
                          ),
                        ),
                        Text(
                          'Submitted: ${submission['submitted_at']}',
                          style: const TextStyle(
                            color: ColorThem.textLightColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // AI Analysis Results Card
                  if (submission['total_score'] != null &&
                      submission['total_score'] > 0)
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
                          Center(
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ColorThem.primaryColor,
                                  width: 3,
                                ),
                              ),
                              child: CircleAvatar(
                                backgroundColor:
                                    ColorThem.primaryColor.withOpacity(0.1),
                                child: Text(
                                  '${submission['total_score']}',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: ColorThem.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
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
                        const SizedBox(height: 12),
                        TextField(
                          controller: _remarksController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText:
                                'Enter your remarks and feedback for the student...',
                            hintStyle: const TextStyle(
                              color: ColorThem.textLightColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: ColorThem.textLightColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: ColorThem.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: _addRemarksAndDeclareResult,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorThem.successColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Declare Result',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: ColorThem.textDarkColor)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: score >= 70
                ? ColorThem.successColor.withOpacity(0.1)
                : ColorThem.warningColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$score/100',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color:
                  score >= 70 ? ColorThem.successColor : ColorThem.warningColor,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }
}
