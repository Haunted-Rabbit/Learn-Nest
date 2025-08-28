import 'package:flutter/material.dart';
import 'topic_content_screen.dart';

class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  final List<Map<String, dynamic>> topics = const [
    {"title": "Variables", "icon": Icons.code},
    {"title": "If-Else", "icon": Icons.compare_arrows},
    {"title": "Loops", "icon": Icons.repeat},
    {"title": "Arrays", "icon": Icons.view_module},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Choose a Topic"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(0, 251, 251, 251),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Color.fromARGB(255, 33, 150, 243)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 100),
          itemCount: topics.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                leading: Icon(
                  topics[index]["icon"],
                  color: const Color.fromARGB(255, 33, 150, 243),
                  size: 30,
                ),
                title: Text(
                  topics[index]["title"],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TopicContentScreen(topic: topics[index]["title"]),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
