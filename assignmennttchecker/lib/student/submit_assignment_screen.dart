import 'dart:convert';
import 'dart:io';
import 'package:assignmennttchecker/color_theme.dart';
import 'package:assignmennttchecker/constants.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:docx_to_text/docx_to_text.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SubmitAssignmentScreen extends StatefulWidget {
  final String assignmentId;
  final String assignmentTitle;

  const SubmitAssignmentScreen({
    super.key,
    required this.assignmentId,
    required this.assignmentTitle,
  });

  @override
  State<SubmitAssignmentScreen> createState() => _SubmitAssignmentScreenState();
}

class _SubmitAssignmentScreenState extends State<SubmitAssignmentScreen> {
  static const _groqKey = '';

  final TextEditingController _topicController = TextEditingController();

  File? _file;
  String? _fileName;
  bool _loading = false;
  String _loadMsg = '';
  bool _submitted = false;
  String _studentId = '';

  @override
  void initState() {
    super.initState();
    _loadStudentId();
    _topicController.text = widget.assignmentTitle;
  }

  Future<void> _loadStudentId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentId = prefs.getString('student_id') ?? '';
    });
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _fileName = result.files.single.name;
        _submitted = false;
      });
    }
  }

  Future<String> _extractText(File file) async {
    final path = file.path.toLowerCase();

    if (path.endsWith('.pdf')) {
      final bytes = await file.readAsBytes();
      final doc = PdfDocument(inputBytes: bytes);
      final text = PdfTextExtractor(doc).extractText();
      doc.dispose();
      if (text.trim().isEmpty) throw Exception('PDF has no extractable text.');
      return text;
    } else {
      final bytes = await file.readAsBytes();
      final text = docxToText(bytes);
      if (text.trim().isEmpty) throw Exception('DOCX has no extractable text.');
      return text;
    }
  }

  Future<Map<String, dynamic>> _analyzeWithAI(String topic, String text) async {
    const url = 'https://api.groq.com/openai/v1/chat/completions';
    final trimmed = text.length > 3000 ? text.substring(0, 3000) : text;

    final prompt = '''
You are a strict academic assignment evaluator.

Topic: "$topic"

Assignment Text:
"""
$trimmed
"""

Analyze this assignment and return ONLY a valid JSON object.
No markdown, no code fences, no extra text. Just raw JSON:

{
  "total_score": <number 0-100>,
  "grammar": {
    "score": <number 0-100>,
    "issues": ["issue 1", "issue 2"]
  },
  "topic_relevance": {
    "score": <number 0-100>,
    "issues": ["issue 1", "issue 2"]
  },
  "correctness": {
    "score": <number 0-100>,
    "issues": ["issue 1", "issue 2"]
  },
  "structure": {
    "score": <number 0-100>,
    "issues": ["issue 1", "issue 2"]
  },
  "overall_feedback": "<2-3 sentence summary>",
  "total_issues_count": <total number of all issues combined>
}
''';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_groqKey',
      },
      body: jsonEncode({
        'model': 'llama-3.1-8b-instant',
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 1000,
        'temperature': 0.3,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('AI analysis error: ${response.body}');
    }

    final raw = (jsonDecode(response.body)['choices'][0]['message']['content']
            as String)
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _saveToDatabase(Map<String, dynamic> result) async {
    List<String> issues(String key) =>
        List<String>.from(result[key]?['issues'] ?? []);

    final body = {
      'student_id': _studentId,
      'assignment_id': widget.assignmentId,
      'total_score': result['total_score'] ?? 0,
      'grammar_score': result['grammar']?['score'] ?? 0,
      'grammar_issues': issues('grammar').join(' | '),
      'relevance_score': result['topic_relevance']?['score'] ?? 0,
      'relevance_issues': issues('topic_relevance').join(' | '),
      'correctness_score': result['correctness']?['score'] ?? 0,
      'correctness_issues': issues('correctness').join(' | '),
      'structure_score': result['structure']?['score'] ?? 0,
      'structure_issues': issues('structure').join(' | '),
      'overall_feedback': result['overall_feedback'] ?? '',
      'total_issues': result['total_issues_count'] ?? 0,
    };

    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}save_submission.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final responseData = jsonDecode(response.body);
    if (responseData['success'] != true) {
      throw Exception('Database error: ${responseData['message']}');
    }
  }

  Future<void> _submitAssignment() async {
    final topic = _topicController.text.trim();

    if (_studentId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student ID not found'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (topic.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter topic'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload a file'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
      _loadMsg = 'Reading document...';
    });

    try {
      final text = await _extractText(_file!);

      setState(() => _loadMsg = 'AI is analyzing your assignment...');
      final result = await _analyzeWithAI(topic, text);

      setState(() => _loadMsg = 'Saving submission to database...');
      await _saveToDatabase(result);

      setState(() {
        _submitted = true;
        _loading = false;
      });

      _reset();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Assignment submitted successfully!'),
          backgroundColor: ColorThem.successColor,
        ),
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _reset() {
    _topicController.text = widget.assignmentTitle;
    setState(() {
      _file = null;
      _fileName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorThem.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorThem.primaryColor,
        elevation: 0,
        title: Text(
          'Submit: ${widget.assignmentTitle}',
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
      body: _loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      ColorThem.primaryColor,
                    ),
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _loadMsg,
                    style: const TextStyle(
                      fontSize: 15,
                      color: ColorThem.textLightColor,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_submitted) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ColorThem.successColor),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: ColorThem.successColor,
                            size: 50,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Assignment Submitted Successfully!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: ColorThem.successColor,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Your assignment has been submitted. You will receive results soon.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorThem.textLightColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorThem.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Go Back'),
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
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
                                Icons.assignment_rounded,
                                color: ColorThem.primaryColor,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Assignment Details',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: ColorThem.textDarkColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Assignment ID',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: ColorThem.backgroundColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              widget.assignmentId,
                              style: const TextStyle(
                                color: ColorThem.textDarkColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Topic',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          TextField(
                            controller: _topicController,
                            decoration: InputDecoration(
                              hintText: 'Enter assignment topic',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: ColorThem.textLightColor,
                                ),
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
                          const Text(
                            'Upload Document',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _pickFile,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 28),
                              decoration: BoxDecoration(
                                color: ColorThem.backgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _file != null
                                      ? ColorThem.successColor
                                      : ColorThem.textLightColor,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    _file != null
                                        ? Icons.check_circle_rounded
                                        : Icons.upload_file_rounded,
                                    size: 44,
                                    color: _file != null
                                        ? ColorThem.successColor
                                        : ColorThem.textLightColor,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _file != null
                                        ? _fileName!
                                        : 'Tap to upload PDF or DOCX',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: _file != null
                                          ? ColorThem.successColor
                                          : ColorThem.textLightColor,
                                    ),
                                  ),
                                  if (_file == null)
                                    const Text(
                                      'Supported: .pdf, .doc, .docx',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: ColorThem.textLightColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitAssignment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorThem.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Submit Assignment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }
}
