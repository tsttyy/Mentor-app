// lib/screens/timetable_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({Key? key}) : super(key: key);

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _subjectCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(); // e.g. "Mon 6–7 PM"
  bool _saving = false;

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream() {
    return _firestore
        .collection('users')
        .doc('demoUser')
        .collection('timetable')
        .orderBy('timeText')
        .snapshots();
  }

  Future<void> _addSlot() async {
    final subject = _subjectCtrl.text.trim();
    final time = _timeCtrl.text.trim();
    if (subject.isEmpty || time.isEmpty) return;
    setState(() => _saving = true);
    try {
      await _firestore
          .collection('users')
          .doc('demoUser')
          .collection('timetable')
          .add({
            'subject': subject,
            'timeText': time,
            'createdAt': FieldValue.serverTimestamp(),
          });
      _subjectCtrl.clear();
      _timeCtrl.clear();
    } catch (e) {
      debugPrint('Error adding slot: $e');
    }
    setState(() => _saving = false);
  }

  Future<void> _deleteSlot(String id) async {
    await _firestore
        .collection('users')
        .doc('demoUser')
        .collection('timetable')
        .doc(id)
        .delete();
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Timetable')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Subject / Topic',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _timeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Day & Time (e.g. Mon 6–7 PM)',
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _addSlot,
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Add Slot'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _stream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No timetable slots yet. Add one above.'),
                  );
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final d = docs[index];
                    final data = d.data();
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(data['subject'] ?? ''),
                        subtitle: Text(data['timeText'] ?? ''),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteSlot(d.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
