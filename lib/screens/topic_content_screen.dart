import 'package:flutter/material.dart';
import 'video_tab.dart';
import 'presentation_tab.dart';
import 'book_tab.dart';

class TopicContentScreen extends StatefulWidget {
  final String topic;
  const TopicContentScreen({super.key, required this.topic});

  @override
  State<TopicContentScreen> createState() => _TopicContentScreenState();
}

class _TopicContentScreenState extends State<TopicContentScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final contentWidgets = [
      VideoTab(topic: widget.topic),
      PresentationTab(topic: widget.topic),
      const BookTab(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.topic)),
      body: contentWidgets[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.ondemand_video),
            label: 'Video',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.picture_as_pdf),
            label: 'Presentation',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Book'),
        ],
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
