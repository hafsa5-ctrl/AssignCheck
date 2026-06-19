import 'dart:io';
import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  String _studentId = '';
  String _studentName = '';
  String _studentEmail = '';
  String _studentAddress = '';
  String _profilePic = '';

  bool _isLoading = true;
  bool _isUpdating = false;

  // Controllers for editing
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  String _selectedRequestType = 'name';
  String _requestValue = '';

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentId = prefs.getString('student_id') ?? '';
      _studentName = prefs.getString('student_name') ?? '';
      _studentEmail = prefs.getString('student_email') ?? '';
    });
    await _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}get_student_profile.php'),
        body: {'student_id': _studentId},
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          _studentAddress = data['address'] ?? '';
          _profilePic = data['profile_pic'] ?? '';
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
          content: Text('Connection error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _updateProfilePic() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _isUpdating = true;
      });

      try {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('${AppConstants.baseUrl}update_profile_pic.php'),
        );
        request.fields['student_id'] = _studentId;
        request.files.add(
          await http.MultipartFile.fromPath('profile_pic', image.path),
        );

        final response = await request.send();
        final responseData = await response.stream.bytesToString();
        final data = jsonDecode(responseData);

        if (data['success'] == true) {
          setState(() {
            _profilePic = data['profile_pic'];
            _isUpdating = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile picture updated!'),
              backgroundColor: ColorThem.successColor,
            ),
          );
        } else {
          setState(() {
            _isUpdating = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'Failed to update'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isUpdating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _sendUpdateRequest() async {
    if (_requestValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter value to update'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}send_update_request.php'),
        body: {
          'student_id': _studentId,
          'request_type': _selectedRequestType,
          'requested_value': _requestValue,
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request sent to teacher!'),
            backgroundColor: ColorThem.successColor,
          ),
        );

        // Clear form
        setState(() {
          _requestValue = '';
          _selectedRequestType = 'name';
          _isUpdating = false;
        });
        Navigator.pop(context);
      } else {
        setState(() {
          _isUpdating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Failed to send request'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showUpdateDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Request Update'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedRequestType,
                  decoration: InputDecoration(
                    labelText: 'What to update?',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'name', child: Text('Name')),
                    DropdownMenuItem(value: 'email', child: Text('Email')),
                    DropdownMenuItem(
                      value: 'password',
                      child: Text('Password'),
                    ),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      _selectedRequestType = value!;
                      _requestValue = '';
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) {
                    setDialogState(() {
                      _requestValue = value;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'New $_selectedRequestType',
                    hintText: 'Enter new $_selectedRequestType',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  obscureText: _selectedRequestType == 'password',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your request will be sent to teacher for approval',
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorThem.textLightColor,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _sendUpdateRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorThem.primaryColor,
                ),
                child: const Text('Send Request'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddressDialog() {
    _addressController.text = _studentAddress;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Address'),
        content: TextField(
          controller: _addressController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Enter your address',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newAddress = _addressController.text.trim();
              if (newAddress.isNotEmpty) {
                setState(() {
                  _isUpdating = true;
                });

                try {
                  final response = await http.post(
                    Uri.parse('${AppConstants.baseUrl}update_address.php'),
                    body: {'student_id': _studentId, 'address': newAddress},
                  );

                  final data = jsonDecode(response.body);

                  if (data['success'] == true) {
                    setState(() {
                      _studentAddress = newAddress;
                      _isUpdating = false;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Address updated!'),
                        backgroundColor: ColorThem.successColor,
                      ),
                    );
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      _isUpdating = false;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(data['message'] ?? 'Failed to update'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } catch (e) {
                  setState(() {
                    _isUpdating = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorThem.primaryColor,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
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
          'My Profile',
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
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Profile Picture
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ColorThem.primaryColor,
                              width: 3,
                            ),
                            image: _profilePic.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(_profilePic),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _profilePic.isEmpty
                              ? CircleAvatar(
                                  radius: 58,
                                  backgroundColor:
                                      ColorThem.primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 60,
                                    color: ColorThem.primaryColor,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _updateProfilePic,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: ColorThem.primaryColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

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
                          spreadRadius: 2,
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.info_rounded,
                              color: ColorThem.primaryColor,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Personal Information',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorThem.textDarkColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          'Student ID',
                          _studentId,
                          Icons.badge_rounded,
                        ),
                        const Divider(),
                        _buildInfoRow(
                          'Name',
                          _studentName,
                          Icons.person_rounded,
                        ),
                        const Divider(),
                        _buildInfoRow(
                          'Email',
                          _studentEmail,
                          Icons.email_rounded,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Address Card
                  GestureDetector(
                    onTap: _showAddressDialog,
                    child: Container(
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
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: ColorThem.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: ColorThem.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Address',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: ColorThem.textDarkColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _studentAddress.isEmpty
                                      ? 'Tap to add address'
                                      : _studentAddress,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _studentAddress.isEmpty
                                        ? ColorThem.textLightColor
                                        : ColorThem.textDarkColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit_rounded,
                            color: ColorThem.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Request Update Button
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
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              color: ColorThem.warningColor,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Request Changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: ColorThem.textDarkColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Need to update your name, email, or password? Send a request to your teacher for approval.',
                          style: TextStyle(
                            fontSize: 13,
                            color: ColorThem.textLightColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _showUpdateDialog,
                            icon: const Icon(Icons.send_rounded),
                            label: const Text('Send Update Request'),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: ColorThem.primaryColor,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: ColorThem.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: ColorThem.textLightColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ColorThem.textDarkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
