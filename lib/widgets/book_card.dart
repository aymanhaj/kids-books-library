import 'package:flutter/material.dart';

import '../models/book_model.dart';
import '../services/storage_service.dart';

class BookCard extends StatefulWidget {
  const BookCard({
    super.key,
    required this.book,
  });

  final BookModel book;

  @override
  State<BookCard> createState() {
    return _BookCardState();
  }
}

class _BookCardState extends State<BookCard> {
  final StorageService _storageService =
      StorageService();

  bool _checking = true;
  bool _downloaded = false;
  bool _downloading = false;
  bool _opening = false;

  double? _progress;

  @override
  void initState() {
    super.initState();

    _checkDownloadStatus();
  }

  Future<void> _checkDownloadStatus() async {
    try {
      final downloaded =
          await _storageService.isDownloaded(
        widget.book,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _downloaded = downloaded;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _checking = false;
      });
    }
  }

  Future<void> _download() async {
    if (_downloading) {
      return;
    }

    setState(() {
      _downloading = true;
      _progress = null;
    });

    try {
      await _storageService.downloadBook(
        widget.book,
        onProgress: (received, total) {
          if (!mounted || total <= 0) {
            return;
          }

          setState(() {
            _progress = received / total;
          });
        },
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _downloaded = true;
      });

      _showMessage(
        'Book downloaded successfully.',
      );
    } catch (error) {
      _showMessage(
        'Download failed: $error',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _downloading = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _open() async {
    if (_opening) {
      return;
    }

    setState(() {
      _opening = true;
    });

    try {
      await _storageService.openBook(
        widget.book,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _downloaded = true;
      });
    } catch (error) {
      _showMessage(
        'Could not open the book: $error',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
        });
      }
    }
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

  String get _sourceLabel {
    if (_storageService.isAssetBook(widget.book)) {
      return 'Included book';
    }

    if (_storageService.isCloudBook(widget.book)) {
      return 'Cloud book';
    }

    return 'Local book';
  }

  IconData get _fileIcon {
    return widget.book.fileType == 'pdf'
        ? Icons.picture_as_pdf
        : Icons.description;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 74,
                  decoration: BoxDecoration(
                    color: Colors.lightBlue.shade50,
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _fileIcon,
                    size: 36,
                    color: Colors.lightBlue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.book.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Ages: ${widget.book.ageCategory}',
                      ),
                      Text(
                        'Type: ${widget.book.fileType.toUpperCase()}',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _sourceLabel,
                        style: TextStyle(
                          color:
                              Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_downloading) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: _progress,
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _checking || _downloading
                            ? null
                            : _download,
                    icon: _downloading
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            _downloaded
                                ? Icons.check
                                : Icons.download,
                          ),
                    label: Text(
                      _downloaded
                          ? 'Downloaded'
                          : 'Download',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        _opening ? null : _open,
                    icon: _opening
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.open_in_new,
                          ),
                    label: Text(
                      _opening
                          ? 'Opening...'
                          : 'Open',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}