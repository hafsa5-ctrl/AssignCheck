import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:assignmennttchecker/role_selection_screen.dart';
import 'package:assignmennttchecker/teacher/add_student_screen.dart';
import 'package:assignmennttchecker/teacher/assignment_detail_screen.dart';
import 'package:assignmennttchecker/teacher/create_assignment_screen.dart';
import 'package:assignmennttchecker/teacher/graded_submissions_screen.dart';
import 'package:assignmennttchecker/teacher/manage_assignments_screen.dart';
import 'package:assignmennttchecker/teacher/manage_students_screen.dart';
import 'package:assignmennttchecker/teacher/pending_requests_screen.dart';
import 'package:assignmennttchecker/teacher/pending_submissions_screen.dart';
import 'package:assignmennttchecker/teacher/request_detail_screen.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  String _teacherName = '';
  Map<String, dynamic> _analytics = {
    'total_assignments': 0,
    'total_students': 0,
    'pending_submissions': 0,
    'graded_submissions': 0,
    'submission_rate': 0,
  };
  List<dynamic> _recentAssignments = [];
  List<dynamic> _recentRequests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeacherData();
    _fetchDashboardData();
  }

  Future<void> _loadTeacherData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _teacherName = prefs.getString('teacher_name') ?? 'Teacher';
    });
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}teacher_dashboard_data.php'),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          _analytics = {
            'total_assignments': data['total_assignments'] ?? 0,
            'total_students': data['total_students'] ?? 0,
            'pending_submissions': data['pending_submissions'] ?? 0,
            'graded_submissions': data['graded_submissions'] ?? 0,
            'submission_rate': data['submission_rate'] ?? 0,
          };
          _recentAssignments = data['recent_assignments'] ?? [];
          _recentRequests = data['recent_requests'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error fetching data: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'Teacher Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: ColorThem.cardColor,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: ColorThem.primaryColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      size: 50,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _teacherName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Teacher Account',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.dashboard_rounded,
                  color: ColorThem.primaryColor,
                ),
                title: const Text('Dashboard'),
                tileColor: Colors.grey.shade100,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.people_rounded,
                  color: ColorThem.primaryColor,
                ),
                title: const Text('Manage Students'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageStudentsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.assignment_rounded,
                  color: ColorThem.primaryColor,
                ),
                title: const Text('Manage Assignments'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>  const ManageAssignmentsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.pending_actions_rounded,
                  color: ColorThem.warningColor,
                ),
                title: const Text('Pending Requests'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PendingRequestsScreen(),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _logout();
                },
              ),
            ],
          ),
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
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    'Welcome back, $_teacherName!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ColorThem.textDarkColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Here\'s what\'s happening with your assignments today',
                    style: const TextStyle(
                      fontSize: 14,
                      color: ColorThem.textLightColor,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Analytics Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildAnalyticsCard(
                          'Total Assignments',
                          _analytics['total_assignments'].toString(),
                          Icons.assignment_rounded,
                          ColorThem.primaryColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ManageAssignmentsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAnalyticsCard(
                          'Total Students',
                          _analytics['total_students'].toString(),
                          Icons.people_rounded,
                          ColorThem.successColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ManageStudentsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAnalyticsCard(
                          'Pending',
                          _analytics['pending_submissions'].toString(),
                          Icons.pending_rounded,
                          ColorThem.warningColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const PendingSubmissionsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAnalyticsCard(
                          'Graded',
                          _analytics['graded_submissions'].toString(),
                          Icons.check_circle_rounded,
                          ColorThem.successColor,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const GradedSubmissionsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAnalyticsCard(
                          'Submission Rate',
                          '${_analytics['submission_rate']}%',
                          Icons.trending_up_rounded,
                          const Color(0xFF06B6D4),
                          () {
                            // Navigate to submissions analytics
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Recent Assignments Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Recent Assignments',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorThem.textDarkColor,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ManageAssignmentsScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'View All',
                                style: TextStyle(color: ColorThem.primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_recentAssignments.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text(
                                'No assignments created yet',
                                style: TextStyle(
                                  color: ColorThem.textLightColor,
                                ),
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _recentAssignments.length > 3
                                ? 3
                                : _recentAssignments.length,
                            separatorBuilder: (context, index) =>
                                const Divider(),
                            itemBuilder: (context, index) {
                              final assignment = _recentAssignments[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: ColorThem.primaryColor.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.assignment_rounded,
                                    color: ColorThem.primaryColor,
                                  ),
                                ),
                                title: Text(
                                  assignment['title'] ?? 'No Title',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: ColorThem.textDarkColor,
                                  ),
                                ),
                                subtitle: Text(
                                  'Due: ${assignment['submission_date'] ?? 'No Date'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ColorThem.textLightColor,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: ColorThem.textLightColor,
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AssignmentDetailScreen(
                                        assignmentId:
                                            assignment['assignment_id'],
                                        title: assignment['title'],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Recent Requests Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Recent Update Requests',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorThem.textDarkColor,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const PendingRequestsScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'View All',
                                style: TextStyle(color: ColorThem.primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_recentRequests.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text(
                                'No pending update requests',
                                style: TextStyle(
                                  color: ColorThem.textLightColor,
                                ),
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _recentRequests.length > 3
                                ? 3
                                : _recentRequests.length,
                            separatorBuilder: (context, index) =>
                                const Divider(),
                            itemBuilder: (context, index) {
                              final request = _recentRequests[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: ColorThem.warningColor.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.edit_note_rounded,
                                    color: ColorThem.warningColor,
                                  ),
                                ),
                                title: Text(
                                  request['student_name'] ?? 'Unknown Student',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: ColorThem.textDarkColor,
                                  ),
                                ),
                                subtitle: Text(
                                  'Request to change ${request['request_type']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ColorThem.textLightColor,
                                  ),
                                ),
                                trailing: Chip(
                                  label: Text(
                                    request['status'] ?? 'pending',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                  backgroundColor:
                                      request['status'] == 'pending'
                                          ? ColorThem.warningColor
                                          : request['status'] == 'approved'
                                              ? ColorThem.successColor
                                              : Colors.red,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => RequestDetailScreen(
                                        requestId: request['id'],
                                        studentId: request['student_id'],
                                        studentName: request['student_name'],
                                        requestType: request['request_type'],
                                        requestedValue:
                                            request['requested_value'],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Quick Actions
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ColorThem.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AddStudentScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.person_add_rounded),
                                label: const Text('Add Student',),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorThem.primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const CreateAssignmentScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Create Assignment'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorThem.successColor,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAnalyticsCard(
    String title,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: ColorThem.textLightColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
