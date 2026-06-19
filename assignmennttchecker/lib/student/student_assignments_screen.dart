import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:assignmennttchecker/student/submit_assignment_screen.dart';
import 'package:flutter/material.dart';
 
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StudentAssignmentsScreen extends StatefulWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  State<StudentAssignmentsScreen> createState() =>
      _StudentAssignmentsScreenState();
}

class _StudentAssignmentsScreenState extends State<StudentAssignmentsScreen> {
  List<dynamic> _assignments = [];
  List<dynamic> _filteredAssignments = [];
  String _studentId = '';
  bool _isLoading = true;
  String _selectedFilter = 'all';
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentId = prefs.getString('student_id') ?? '';
    });
    await _fetchAssignments();
  }

  Future<void> _fetchAssignments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}student_assignments.php'),
        body: {'student_id': _studentId},
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          _assignments = data['assignments'];
          _filteredAssignments = _assignments;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load assignments'),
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

  void _filterAssignments(String filter) {
    setState(() {
      _selectedFilter = filter;
      if (filter == 'all') {
        _filteredAssignments = _assignments;
      } else if (filter == 'pending') {
        _filteredAssignments =
            _assignments.where((a) => a['status'] == 'pending').toList();
      } else if (filter == 'submitted') {
        _filteredAssignments =
            _assignments.where((a) => a['status'] == 'submitted').toList();
      } else if (filter == 'results') {
        _filteredAssignments =
            _assignments.where((a) => a['result_declared'] == 1).toList();
      }
      _applySearch();
    });
  }

  void _applySearch() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      _filterAssignments(_selectedFilter);
    } else {
      setState(() {
        _filteredAssignments = _filteredAssignments.where((a) {
          return a['title'].toLowerCase().contains(query) ||
              a['assignment_id'].toLowerCase().contains(query);
        }).toList();
      });
    }
  }

  void _searchAssignments(String query) {
    if (query.isEmpty) {
      _filterAssignments(_selectedFilter);
    } else {
      setState(() {
        _filteredAssignments = _filteredAssignments.where((a) {
          return a['title'].toLowerCase().contains(query.toLowerCase()) ||
              a['assignment_id'].toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  String _getStatusText(Map<String, dynamic> assignment) {
    if (assignment['result_declared'] == 1) {
      return 'Result Declared';
    } else if (assignment['status'] == 'submitted') {
      return 'Submitted';
    } else {
      return 'Pending';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Result Declared':
        return ColorThem.successColor;
      case 'Submitted':
        return const Color(0xFF8B5CF6);
      default:
        return ColorThem.warningColor;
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
          'My Assignments',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: ColorThem.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _searchAssignments,
                decoration: InputDecoration(
                  hintText: 'Search by title or ID...',
                  hintStyle: const TextStyle(color: ColorThem.textLightColor),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: ColorThem.primaryColor,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: ColorThem.textLightColor,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _searchAssignments('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: ColorThem.cardColor,
                ),
              ),
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Pending', 'pending'),
                const SizedBox(width: 8),
                _buildFilterChip('Submitted', 'submitted'),
                const SizedBox(width: 8),
                _buildFilterChip('Results', 'results'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Assignments List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ColorThem.primaryColor,
                      ),
                    ),
                  )
                : _filteredAssignments.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.assignment_turned_in_rounded,
                              size: 64,
                              color: ColorThem.textLightColor,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No assignments found',
                              style: TextStyle(
                                fontSize: 16,
                                color: ColorThem.textLightColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredAssignments.length,
                        itemBuilder: (context, index) {
                          final assignment = _filteredAssignments[index];
                          final statusText = _getStatusText(assignment);
                          final statusColor = _getStatusColor(statusText);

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
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  if (assignment['result_declared'] == 1) {
                                    // Show result
                                  } else if (assignment['status'] ==
                                      'submitted') {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Assignment already submitted',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            SubmitAssignmentScreen(
                                          assignmentId:
                                              assignment['assignment_id'],
                                          assignmentTitle: assignment['title'],
                                        ),
                                      ),
                                    ).then((_) => _fetchAssignments());
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          assignment['result_declared'] == 1
                                              ? Icons.grade_rounded
                                              : assignment['status'] ==
                                                      'submitted'
                                                  ? Icons.check_circle_rounded
                                                  : Icons.pending_rounded,
                                          color: statusColor,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              assignment['title'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: ColorThem.textDarkColor,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'ID: ${assignment['assignment_id']}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: ColorThem.textLightColor,
                                              ),
                                            ),
                                            Text(
                                              'Due: ${assignment['submission_date']}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: ColorThem.textLightColor,
                                              ),
                                            ),
                                            if (assignment['total_score'] !=
                                                    null &&
                                                assignment['total_score'] > 0)
                                              Text(
                                                'Score: ${assignment['total_score']}/100',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: statusColor,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          statusText,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String filterValue) {
    return FilterChip(
      label: Text(label),
      selected: _selectedFilter == filterValue,
      onSelected: (selected) {
        if (selected) {
          _filterAssignments(filterValue);
        }
      },
      backgroundColor: ColorThem.cardColor,
      selectedColor: ColorThem.primaryColor.withOpacity(0.2),
      checkmarkColor: ColorThem.primaryColor,
      labelStyle: TextStyle(
        color: _selectedFilter == filterValue
            ? ColorThem.primaryColor
            : ColorThem.textLightColor,
        fontWeight: _selectedFilter == filterValue
            ? FontWeight.w600
            : FontWeight.normal,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: _selectedFilter == filterValue
              ? ColorThem.primaryColor
              : ColorThem.textLightColor.withOpacity(0.3),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
