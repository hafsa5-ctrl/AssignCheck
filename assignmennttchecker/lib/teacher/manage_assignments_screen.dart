import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:assignmennttchecker/teacher/assignment_detail_screen.dart';
import 'package:assignmennttchecker/teacher/create_assignment_screen.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageAssignmentsScreen extends StatefulWidget {
  const ManageAssignmentsScreen({super.key});

  @override
  State<ManageAssignmentsScreen> createState() =>
      _ManageAssignmentsScreenState();
}

class _ManageAssignmentsScreenState extends State<ManageAssignmentsScreen> {
  List<dynamic> _assignments = [];
  List<dynamic> _filteredAssignments = [];
  bool _isLoading = true;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchAssignments();
  }

  Future<void> _fetchAssignments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}get_assignments.php'),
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

  Future<void> _deleteAssignment(String assignmentId, String title) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Assignment'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: ColorThem.textLightColor),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() {
                _isLoading = true;
              });

              try {
                final response = await http.post(
                  Uri.parse('${AppConstants.baseUrl}delete_assignment.php'),
                  body: {'assignment_id': assignmentId},
                );

                final data = jsonDecode(response.body);

                if (data['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Assignment deleted successfully'),
                      backgroundColor: ColorThem.successColor,
                    ),
                  );
                  _fetchAssignments();
                } else {
                  setState(() {
                    _isLoading = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        data['message'] ?? 'Failed to delete assignment',
                      ),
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
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _searchAssignments(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredAssignments = _assignments;
      } else {
        _filteredAssignments = _assignments.where((assignment) {
          return assignment['title'].toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
              assignment['assignment_id'].toLowerCase().contains(
                    query.toLowerCase(),
                  );
        }).toList();
      }
    });
  }

  String _getStatus(DateTime submissionDate) {
    final now = DateTime.now();
    if (submissionDate.isBefore(now)) {
      return 'Expired';
    } else {
      return 'Active';
    }
  }

  Color _getStatusColor(String status) {
    return status == 'Active' ? ColorThem.successColor : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: const Text(
          'Manage Assignments',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateAssignmentScreen(),
                ),
              ).then((_) => _fetchAssignments());
            },
          ),
        ],
      ),
      body: Column(
        children: [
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
                  hintText: 'Search by title, ID',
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
                              Icons.assignment_outlined,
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
                          final submissionDate = DateTime.parse(
                            assignment['submission_date'],
                          );
                          final status = _getStatus(submissionDate);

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
                            child: Column(
                              children: [
                                ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: ColorThem.primaryColor.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.assignment_rounded,
                                      color: ColorThem.primaryColor,
                                      size: 28,
                                    ),
                                  ),
                                  title: Text(
                                    assignment['title'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: ColorThem.textDarkColor,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(
                                        'ID: ${assignment['assignment_id']}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: ColorThem.textLightColor,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            'Due: ${assignment['submission_date']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: ColorThem.textLightColor,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(
                                                status,
                                              ).withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                8,
                                              ),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: _getStatusColor(status),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_rounded,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        onPressed: () => _deleteAssignment(
                                          assignment['assignment_id'],
                                          assignment['title'],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (assignment['description'] != null &&
                                    assignment['description'].isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      16,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        assignment['description'],
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: ColorThem.textLightColor,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
