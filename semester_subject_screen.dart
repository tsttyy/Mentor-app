import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SemesterSubjectScreen extends StatelessWidget {
  const SemesterSubjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final branch = args['branch'];

    return Scaffold(
      appBar: AppBar(title: Text("$branch - Semesters")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('btech_courses')
            .doc(branch)
            .collection('semesters')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final semesters = snapshot.data?.docs ?? [];
          return ListView.builder(
            itemCount: semesters.length,
            itemBuilder: (context, index) {
              final sem = semesters[index];
              return ListTile(
                title: Text("Semester ${sem.id.toUpperCase()}"),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/subjectList',
                    arguments: {'branch': branch, 'semester': sem.id},
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
