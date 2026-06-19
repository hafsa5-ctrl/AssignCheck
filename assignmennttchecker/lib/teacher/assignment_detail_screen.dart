import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:assignmennttchecker/teacher/graded_submissions_screen.dart';
import 'package:assignmennttchecker/teacher/pending_submissions_screen.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

class AssignmentDetailScreen extends StatefulWidget {
  final String assignmentId;
  final String title;

  const AssignmentDetailScreen({
    super.key,
    required this.assignmentId,
    required this.title,
  });

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  List<dynamic> _submissions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssignmentSubmissions();
  }

  Future<void> _fetchAssignmentSubmissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}get_assignment_submissions.php'),
        body: {'assignment_id': widget.assignmentId},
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

  String _getStatus(String status, int resultDeclared) {
    if (resultDeclared == 1) {
      return 'Graded';
    } else if (status == 'submitted') {
      return 'Submitted';
    } else {
      return 'Pending';
    }
  }

  Color _getStatusColor(String displayStatus) {
    switch (displayStatus) {
      case 'Graded':
        return ColorThem.successColor;
      case 'Submitted':
        return ColorThem.warningColor;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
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
                        Icons.assignment_rounded,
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
                        'Students haven\'t submitted this assignment',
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
                    final status = _getStatus(
                      submission['status'],
                      submission['result_declared'],
                    );
                    final statusColor = _getStatusColor(status);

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
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            submission['result_declared'] == 1
                                ? Icons.check_circle_rounded
                                : submission['status'] == 'submitted'
                                    ? Icons.pending_rounded
                                    : Icons.schedule_rounded,
                            color: statusColor,
                            size: 28,
                          ),
                        ),
                        title: Text(
                          submission['student_name'],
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
                              'ID: ${submission['student_id']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: ColorThem.textLightColor,
                              ),
                            ),
                            Text(
                              'Submitted: ${submission['submitted_at'] ?? 'Not submitted'}',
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
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                        onTap: () {
                          if (submission['result_declared'] == 1) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    GradedSubmissionDetailScreen(
                                  submission: submission,
                                ),
                              ),
                            );
                          } else if (submission['status'] == 'submitted') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SubmissionDetailScreen(
                                    submission: submission),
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
