import 'package:flutter/material.dart';
import '../data/enquiry_api_service.dart';

class AddEnquiryPage extends StatefulWidget {
  const AddEnquiryPage({super.key});

  @override
  State<AddEnquiryPage> createState() => _AddEnquiryPageState();
}

class _AddEnquiryPageState extends State<AddEnquiryPage> {
  final _formKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  final EnquiryApiService _apiService = EnquiryApiService();

  List<dynamic> _sources = [];
  List<dynamic> _courses = [];

  int? _selectedSourceId;
  int? _selectedCourseId;

  bool _isLoading = false;
  bool _isDropdownLoading = true;
  String _selectedLeadTemperature = 'cold';

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    try {
      final sources = await _apiService.getSources();
      final courses = await _apiService.getCourses();

      if (!mounted) return;

      setState(() {
        _sources = sources;
        _courses = courses;
        _isDropdownLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isDropdownLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load dropdown data: $e')),
      );
    }
  }

  Future<void> _submitEnquiry() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _apiService.createEnquiry(
        studentName: _studentNameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        sourceId: _selectedSourceId,
        courseId: _selectedCourseId,
        leadTemperature: _selectedLeadTemperature,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Enquiry created')),
      );

      _studentNameController.clear();
      _phoneController.clear();
      _emailController.clear();

      setState(() {
        _selectedSourceId = null;
        _selectedCourseId = null;
        _selectedLeadTemperature = 'cold';
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create enquiry: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDropdownLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create New Enquiry',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enter enquiry details below',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 600;

                        if (isWide) {
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _studentNameController,
                                      decoration: const InputDecoration(
                                        labelText: 'Student Name',
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Student name is required';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _phoneController,
                                      decoration: const InputDecoration(
                                        labelText: 'Phone',
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Phone is required';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _emailController,
                                      decoration: const InputDecoration(
                                        labelText: 'Email',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: DropdownButtonFormField<int>(
                                      value: _selectedSourceId,
                                      decoration: const InputDecoration(
                                        labelText: 'Source',
                                      ),
                                      items: _sources.map((source) {
                                        return DropdownMenuItem<int>(
                                          value: source['id'] as int,
                                          child: Text(
                                            source['name'].toString(),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedSourceId = value;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<int>(
                                value: _selectedCourseId,
                                decoration: const InputDecoration(
                                  labelText: 'Course',
                                ),
                                items: _courses.map((course) {
                                  return DropdownMenuItem<int>(
                                    value: course['id'] as int,
                                    child: Text(course['name'].toString()),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCourseId = value;
                                  });
                                },
                              ),

                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _selectedLeadTemperature,
                                decoration: const InputDecoration(
                                  labelText: 'Lead Temperature',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'hot',
                                    child: Text('Hot'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'warm',
                                    child: Text('Warm'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'cold',
                                    child: Text('Cold'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'lost',
                                    child: Text('Lost'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedLeadTemperature = value ?? 'cold';
                                  });
                                },
                              ),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            TextFormField(
                              controller: _studentNameController,
                              decoration: const InputDecoration(
                                labelText: 'Student Name',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Student name is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _phoneController,
                              decoration: const InputDecoration(
                                labelText: 'Phone',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Phone is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<int>(
                              value: _selectedSourceId,
                              decoration: const InputDecoration(
                                labelText: 'Source',
                              ),
                              items: _sources.map((source) {
                                return DropdownMenuItem<int>(
                                  value: source['id'] as int,
                                  child: Text(source['name'].toString()),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedSourceId = value;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<int>(
                              value: _selectedCourseId,
                              decoration: const InputDecoration(
                                labelText: 'Course',
                              ),
                              items: _courses.map((course) {
                                return DropdownMenuItem<int>(
                                  value: course['id'] as int,
                                  child: Text(course['name'].toString()),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedCourseId = value;
                                });
                              },
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitEnquiry,
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : const Text('Submit Enquiry'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
