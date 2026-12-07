
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class PdfNotesScreen extends StatefulWidget {
  const PdfNotesScreen({super.key});

  @override
  State<PdfNotesScreen> createState() => _PdfNotesScreenState();
}

class _PdfNotesScreenState extends State<PdfNotesScreen> {
  PlatformFile? selectedFile;
  bool isSummarizing = false;

  Future<void> pickPDF() async {
    try {
      final List<PlatformFile> result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result.isNotEmpty) {
        setState(() {
          selectedFile = result.first;
        });
      }
    } catch (e) {
      if (!mounted) return;
      showMessage('PDF select nahi ho saki: $e');
    }
  }

  void removePDF() {
    setState(() {
      selectedFile = null;
    });
  }

  Future<void> summarizePDF() async {
    if (selectedFile == null) {
      showMessage('Pehle PDF select karein.');
      return;
    }

    setState(() {
      isSummarizing = true;
    });

    // Demo operation: real AI summarization abhi connected nahi hai.
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      isSummarizing = false;
    });

    showMessage(
      'Demo complete! AI summarization baad mein connect hogi.',
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor =
    isDark ? const Color(0xFF252A40) : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Notes'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=1200',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.indigo,
                        child: const Icon(
                          Icons.picture_as_pdf,
                          color: Colors.white,
                          size: 70,
                        ),
                      );
                    },
                  ),
                  Container(
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.picture_as_pdf,
                          color: Colors.white,
                          size: 55,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Your PDF Study Notes',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Upload and manage your notes',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Upload PDF',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select your study material in PDF format.',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.indigo),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          size: 65,
                          color: Colors.indigo,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Choose PDF File',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Only PDF files are supported',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: pickPDF,
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Browse Files'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  if (selectedFile != null) ...[
                    Text(
                      'Selected File',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedFile!.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: removePDF,
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed:
                      isSummarizing ? null : summarizePDF,
                      icon: isSummarizing
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        isSummarizing
                            ? 'Processing...'
                            : 'Summarize PDF',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ],

                  const SizedBox(height: 25),
                  Text(
                    'Note: AI summarization is currently a demo.',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 12,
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
}
