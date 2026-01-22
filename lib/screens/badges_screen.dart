import 'package:flutter/material.dart';
import '../services/stats_service.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({Key? key}) : super(key: key);

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _badges = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StatsService.instance.getBadgesForUser('demoUser');
    setState(() {
      _badges = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements & Badges')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: _badges.length,
              itemBuilder: (context, index) {
                final b = _badges[index];
                final unlocked = b['unlocked'] == true;
                return Container(
                  decoration: BoxDecoration(
                    color: unlocked
                        ? Colors.amber.shade100
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: unlocked
                          ? Colors.amber.shade700
                          : Colors.grey.shade400,
                      width: 1.2,
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        unlocked ? Icons.emoji_events : Icons.lock_outline,
                        size: 32,
                        color: unlocked ? Colors.amber.shade800 : Colors.grey,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b['title'] ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: unlocked
                              ? Colors.black87
                              : Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        b['desc'] ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: unlocked
                              ? Colors.black54
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
