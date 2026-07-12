import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/book_model.dart';
import '../services/firestore_service.dart';
import '../services/local_books_service.dart';
import '../services/storage_service.dart';

class UploadBookScreen extends StatefulWidget {
  const UploadBookScreen({
    super.key,
    required this.ageCategory,
    required this.fileType,
  });

  final String ageCategory;
  final String fileType;

  @override
  State<UploadBookScreen> createState() {
    return _UploadBookScreenState();
  }
}

class _UploadBookScreenState
    extends State<UploadBookScreen> {
  final TextEditingController _titleController =
      TextEditingController();

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final StorageService _storageService =
      StorageService();

  final FirestoreService _firestoreService =
      FirestoreService();

  final LocalBooksService _localBooksService =
      LocalBooksService();

  File? _selectedFile;
  String? _fileName;

  bool _uploading = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String get _extension {
    return widget.fileType == 'pdf'
        ? 'pdf'
        : 'docx';
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: [_extension],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final selected = result.files.single;

      if (selected.path == null) {
        _showMessage(
          'Could not access the selected file.',
          isError: true,
        );
        return;
      }

      final file = File(selected.path!);

      if (!await file.exists()) {
        _showMessage(
          'The selected file does not exist.',
          isError: true,
        );
        return;
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedFile = file;
        _fileName = selected.name;
      });
    } catch (error) {
      _showMessage(
        'Could not choose the file: $error',
        isError: true,
      );
    }
  }

  Future<void> _upload() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedFile == null || _fileName == null) {
      _showMessage(
        'Please choose a book file first.',
        isError: true,
      );
      return;
    }

    setState(() {
      _uploading = true;
    });

    try {
      final uploadedToCloud =
          await _tryCloudUpload();

      if (uploadedToCloud) {
        if (!mounted) {
          return;
        }

        _showMessage(
          'Book uploaded to Firebase successfully.',
        );

        Navigator.of(context).pop(true);
        return;
      }

      await _saveLocally();

      if (!mounted) {
        return;
      }

      _showMessage(
        'Firebase Storage is unavailable. '
        'The book was saved locally on this device.',
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      _showMessage(
        'Upload failed: $error',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploading = false;
        });
      }
    }
  }

  /*
   * קודם מנסים ענן.
   *
   * true  = הצליח בענן
   * false = לא הצליח, צריך לעבור ל-local
   */
  Future<bool> _tryCloudUpload() async {
    try {
      final cloudUrl = await _storageService
          .uploadBookFile(
            file: _selectedFile!,
            ageCategory: widget.ageCategory,
            fileType: widget.fileType,
            fileName: _fileName!,
          )
          .timeout(
            const Duration(seconds: 12),
          );

      final cloudBook = BookModel(
        id: '',
        title: _titleController.text.trim(),
        ageCategory: widget.ageCategory,
        fileType: widget.fileType,
        fileName: _fileName!,
        fileUrl: cloudUrl,
        uploadedAt: DateTime.now(),
      );

      await _firestoreService.addBook(
        cloudBook,
      );

      return true;
    } on TimeoutException catch (error) {
      debugPrint(
        'Firebase upload timeout: $error',
      );

      return false;
    } catch (error, stackTrace) {
      debugPrint(
        'Firebase upload failed: $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  Future<void> _saveLocally() async {
    final localPath =
        await _storageService.saveBookLocally(
      sourceFile: _selectedFile!,
      ageCategory: widget.ageCategory,
      fileType: widget.fileType,
      fileName: _fileName!,
    );

    final localBook = BookModel(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      ageCategory: widget.ageCategory,
      fileType: widget.fileType,
      fileName: _fileName!,
      fileUrl: localPath,
      uploadedAt: DateTime.now(),
    );

    await _localBooksService.addBook(
      localBook,
    );
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedType =
        widget.fileType == 'pdf'
            ? 'PDF'
            : 'DOCX';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Upload Book - Ages ${widget.ageCategory}',
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  enabled: !_uploading,
                  textInputAction:
                      TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Book title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Enter a title';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed:
                      _uploading ? null : _pickFile,
                  icon: const Icon(
                    Icons.attach_file,
                  ),
                  label: Text(
                    _fileName == null
                        ? 'Choose $displayedType file'
                        : _fileName!,
                  ),
                ),
                if (_fileName != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Selected: $_fileName',
                          overflow:
                              TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const Spacer(),
                FilledButton.icon(
                  onPressed:
                      _uploading ? null : _upload,
                  icon: _uploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.cloud_upload,
                        ),
                  label: Text(
                    _uploading
                        ? 'Checking cloud...'
                        : 'Upload Book',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'The application first tries Firebase. '
                  'If Firebase is unavailable, the book '
                  'is saved locally.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}