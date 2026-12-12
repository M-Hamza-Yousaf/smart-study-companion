
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../services/ai_service.dart';
import '../services/database_service.dart';

class PdfNotesScreen extends StatefulWidget {
  const PdfNotesScreen({super.key});

  @override
  State<PdfNotesScreen> createState() => _PdfNotesScreenState();
}

class _PdfNotesScreenState extends State<PdfNotesScreen> {
  final AIService _aiService = AIService();
  final DatabaseService _databaseService = DatabaseService();

  String _fileName = '';
  String _summary = '';
  bool _loading = false;
  bool _saving = false;
  String? _error;

  Future<void> _pickAndSummarizePdf() async {
    setState(() {
      _error = null;
      _summary = '';
      _fileName = '';
      _loading = true;
    });

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (files.isEmpty) {
        if (mounted) {
          setState(() => _loading = false);
        }
        return;
      }

      final selectedFile = files.first;

      // Read selected PDF using XFile.
      final pdfFile = selectedFile.xFile;

      // Check PDF size (maximum 10 MB).
      final fileSize = await pdfFile.length();

      if (fileSize > 10 * 1024 * 1024) {
        throw Exception('PDF size must be 10 MB or less.');
      }

      if (mounted) {
        setState(() {
          _fileName = selectedFile.name;
        });
      }

      final bytes = await pdfFile.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Unable to read the selected PDF.');
      }

      final document = PdfDocument(inputBytes: bytes);

      String extractedText;

      try {
        extractedText = PdfTextExtractor(document).extractText();
      } finally {
        document.dispose();
      }

      if (extractedText.trim().isEmpty) {
        throw Exception(
          'No readable text found. This PDF may contain scanned images.',
        );
      }

      if (extractedText.length > 30000) {
        extractedText = extractedText.substring(0, 30000);
      }

      final summary = await _aiService.summarizePdf(extractedText);

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _saveSummary() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showError('Please login again.');
      return;
    }

    if (_summary.trim().isEmpty) {
      _showError('There is no summary to save.');
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await _databaseService.saveNote(
        uid: user.uid,
        title: 'PDF Summary: $_fileName',
        content: _summary,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF summary saved successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showError('Could not save summary: $e');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Notes & Summary'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?auto=format&fit=crop&w=1200&q=85',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF211B45),
                      Color(0xFF6750A4),
                      Color(0xFFB7A7D9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              );
            },
          ),

          Container(
            color: Colors.black.withValues(alpha: 0.40),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 15),

                const Icon(
                  Icons.picture_as_pdf,
                  size: 75,
                  color: Colors.white,
                ),

                const SizedBox(height: 15),

                const Text(
                  'AI PDF Summarizer',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Select a PDF and let AI prepare easy-to-understand '
                      'study notes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6750A4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _loading ? null : _pickAndSummarizePdf,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Select PDF File'),
                ),

                if (_fileName.isNotEmpty) ...[
                  const SizedBox(height: 15),
                  Card(
                    color: Colors.white.withValues(alpha: 0.95),
                    child: ListTile(
                      leading: const Icon(
                        Icons.picture_as_pdf,
                        color: Colors.red,
                      ),
                      title: Text(
                        _fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: const Text('Selected PDF'),
                    ),
                  ),
                ],

                if (_loading) ...[
                  const SizedBox(height: 25),
                  const Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                          color: Colors.white,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Extracting text and generating summary...',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],

                if (_error != null) ...[
                  const SizedBox(height: 15),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _loading ? null : _pickAndSummarizePdf,
                    child: const Text('Try Again'),
                  ),
                ],

                if (_summary.isNotEmpty) ...[
                  const SizedBox(height: 25),

                  const Text(
                    'AI Generated Summary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Card(
                    color: Colors.white.withValues(alpha: 0.96),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(
                        _summary,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveSummary,
                    icon: const Icon(Icons.bookmark_add),
                    label: Text(
                      _saving ? 'Saving...' : 'Save Summary to Notes',
                    ),
                  ),
                ],

                const SizedBox(height: 15),

                const Text(
                  'Note: Maximum PDF size is 10 MB. Scanned PDFs '
                      'without selectable text may not work. PDF text is '
                      'sent to the AI service for summarization, so avoid '
                      'uploading private or confidential documents.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
