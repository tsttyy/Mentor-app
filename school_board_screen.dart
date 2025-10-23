import 'package:flutter/material.dart';

class SchoolBoardScreen extends StatelessWidget {
  const SchoolBoardScreen({super.key});

  final boards = const ['CBSE', 'ICSE', 'SSC'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Board")),
      body: ListView.builder(
        itemCount: boards.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(boards[index]),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.pushNamed(
              context,
              '/schoolClass',
              arguments: {'board': boards[index]},
            ),
          );
        },
      ),
    );
  }
}
