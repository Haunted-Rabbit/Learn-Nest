import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:flutter/foundation.dart';
import 'package:universal_html/html.dart' as html;

class PresentationTab extends StatefulWidget {
  final String topic;
  const PresentationTab({super.key, required this.topic});

  @override
  State<PresentationTab> createState() => _PresentationTabState();
}

class _PresentationTabState extends State<PresentationTab> {
  String _mapTopicToFile(String topic) {
    switch (topic.toLowerCase()) {
      case 'variables':
        return 'variables.pdf';
      case 'if-else':
        return 'iff-else.pdf';
      case 'loops':
        return 'loop.pdf';
      case 'arrays':
        return 'array.pdf';
      default:
        return 'variables.pdf';
    }
  }

  Future<void> _openPdfInWeb(BuildContext context, String filename) async {
    try {
      final byteData = await rootBundle.load('assets/$filename');
      final bytes = byteData.buffer.asUint8List();
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.window.open(url, '_blank');
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      if (!mounted) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening PDF: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = _mapTopicToFile(widget.topic);

    if (kIsWeb) {
      return Center(
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  size: 64,
                  color: Colors.indigo,
                ),
                const SizedBox(height: 20),
                Text(
                  '${widget.topic} - Presentation',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    if (mounted && context.mounted) {
                      _openPdfInWeb(context, file);
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text("Open Presentation"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      return SfPdfViewer.asset('assets/$file');
    }
  }
}
