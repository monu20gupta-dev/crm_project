import 'package:flutter/material.dart';
import '../data/enquiry_api_service.dart';
import 'enquiry_detail_page.dart';

class EnquiriesListPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const EnquiriesListPage({super.key, required this.user});
  @override
  State<EnquiriesListPage> createState() => _EnquiriesListPageState();
}

class _EnquiriesListPageState extends State<EnquiriesListPage> {
  final EnquiryApiService _apiService = EnquiryApiService();

  List<dynamic> _allEnquiries = [];
  List<dynamic> _filteredEnquiries = [];

  bool _isLoading = true;

  String _searchText = '';
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadEnquiries();
  }

  Future<void> _loadEnquiries() async {
    try {
      final data = await _apiService.getEnquiries(widget.user);
      if (!mounted) return;

      setState(() {
        _allEnquiries = data;
        _isLoading = false;
      });

      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    List<dynamic> temp = List.from(_allEnquiries);

    if (_selectedStatus != 'all') {
      temp = temp.where((e) {
        return (e['status'] ?? '').toString() == _selectedStatus;
      }).toList();
    }

    if (_searchText.trim().isNotEmpty) {
      final query = _searchText.toLowerCase().trim();

      temp = temp.where((e) {
        final name = (e['student_name'] ?? '').toString().toLowerCase();
        final phone = (e['phone'] ?? '').toString().toLowerCase();
        final email = (e['email'] ?? '').toString().toLowerCase();

        return name.contains(query) ||
            phone.contains(query) ||
            email.contains(query);
      }).toList();
    }

    setState(() {
      _filteredEnquiries = temp;
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new':
        return Colors.blue;
      case 'contacted':
        return Colors.orange;
      case 'converted':
        return Colors.green;
      case 'lost':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildTemperatureBadge(String temp) {
    Color color;

    switch (temp) {
      case 'hot':
        color = Colors.red;
        break;
      case 'warm':
        color = Colors.orange;
        break;
      case 'cold':
        color = Colors.blue;
        break;
      case 'lost':
        color = Colors.grey;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        temp.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadEnquiries,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        TextField(
                          decoration: const InputDecoration(
                            hintText: 'Search by name, phone, email',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            _searchText = value;
                            _applyFilters();
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Filter by Status',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'all', child: Text('All')),
                            DropdownMenuItem(value: 'new', child: Text('New')),
                            DropdownMenuItem(
                              value: 'contacted',
                              child: Text('Contacted'),
                            ),
                            DropdownMenuItem(
                              value: 'converted',
                              child: Text('Converted'),
                            ),
                            DropdownMenuItem(
                              value: 'lost',
                              child: Text('Lost'),
                            ),
                          ],
                          onChanged: (value) {
                            _selectedStatus = value ?? 'all';
                            _applyFilters();
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _filteredEnquiries.isEmpty
                        ? const Center(child: Text('No enquiries found'))
                        : ListView.builder(
                            itemCount: _filteredEnquiries.length,
                            itemBuilder: (context, index) {
                              final e = _filteredEnquiries[index];

                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: ListTile(
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EnquiryDetailPage(
                                          enquiry: e,
                                          user: widget.user,
                                        ),
                                      ),
                                    );
                                    _loadEnquiries();
                                  },
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              (e['student_name'] ?? '')
                                                  .toString(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            _buildTemperatureBadge(
                                              (e['lead_temperature'] ?? 'cold')
                                                  .toString(),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if ((e['status'] ?? '') == 'converted')
                                        const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                          size: 18,
                                        ),
                                      if ((e['status'] ?? '') == 'lost')
                                        const Icon(
                                          Icons.cancel,
                                          color: Colors.red,
                                          size: 18,
                                        ),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.phone,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text((e['phone'] ?? '').toString()),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.school,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            (e['course_name'] ?? '-')
                                                .toString(),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.campaign,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            (e['source_name'] ?? '-')
                                                .toString(),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(
                                        (e['status'] ?? '').toString(),
                                      ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      (e['status'] ?? '').toString(),
                                      style: TextStyle(
                                        color: _getStatusColor(
                                          (e['status'] ?? '').toString(),
                                        ),
                                        fontWeight: FontWeight.bold,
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
            ),
    );
  }
}
