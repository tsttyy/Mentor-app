import 'package:flutter/material.dart';

class SchoolClassScreen extends StatelessWidget {
  SchoolClassScreen({super.key});

  final classes = List.generate(12, (index) => 'Class ${index + 1}');

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final board = args['board'];

    return Scaffold(
      appBar: AppBar(title: Text("Select $board Class")),
      body: ListView.builder(
        itemCount: classes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(classes[index]),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.pushNamed(
              context,
              '/schoolSubjects',
              arguments: {'board': board, 'class': classes[index]},
            ),
          );
        },
      ),
    );
  }
}
