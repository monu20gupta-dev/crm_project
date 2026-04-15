import 'package:flutter/material.dart';
import '../../enquiries/data/enquiry_api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final EnquiryApiService _apiService = EnquiryApiService();

  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final data = await _apiService.getDashboardStats();
      if (!mounted) return;

      setState(() {
        _stats = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _value(String key) {
    return (_stats[key] ?? '0').toString();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadStats,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Dashboard Overview',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 800;

              final cards = [
                _buildStatCard(
                  title: 'Total Enquiries',
                  value: _value('total_enquiries'),
                  icon: Icons.people,
                  color: Colors.indigo,
                ),
                _buildStatCard(
                  title: 'New',
                  value: _value('new_enquiries'),
                  icon: Icons.fiber_new,
                  color: Colors.blue,
                ),
                _buildStatCard(
                  title: 'Contacted',
                  value: _value('contacted_enquiries'),
                  icon: Icons.call,
                  color: Colors.orange,
                ),
                _buildStatCard(
                  title: 'Converted',
                  value: _value('converted_enquiries'),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                _buildStatCard(
                  title: 'Lost',
                  value: _value('lost_enquiries'),
                  icon: Icons.cancel,
                  color: Colors.red,
                ),
                _buildStatCard(
                  title: 'Hot Leads',
                  value: _value('hot_leads'),
                  icon: Icons.local_fire_department,
                  color: Colors.red,
                ),
                _buildStatCard(
                  title: 'Warm Leads',
                  value: _value('warm_leads'),
                  icon: Icons.wb_sunny,
                  color: Colors.orange,
                ),
                _buildStatCard(
                  title: 'Cold Leads',
                  value: _value('cold_leads'),
                  icon: Icons.ac_unit,
                  color: Colors.blue,
                ),
                _buildStatCard(
                  title: 'Overdue Tasks',
                  value: _value('overdue_tasks'),
                  icon: Icons.warning_amber_rounded,
                  color: Colors.deepOrange,
                ),
                _buildStatCard(
                  title: 'Today Follow-ups',
                  value: _value('today_followups'),
                  icon: Icons.today,
                  color: Colors.teal,
                ),
              ];

              if (isWide) {
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: cards
                      .map(
                        (card) => SizedBox(
                          width: (constraints.maxWidth - 16) / 2,
                          child: card,
                        ),
                      )
                      .toList(),
                );
              }

              return Column(
                children: cards
                    .map(
                      (card) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: card,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
