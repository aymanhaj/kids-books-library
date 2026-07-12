import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/book_model.dart';

class LocalBooksService {
  static const String _metadataFileName = 'local_books.json';

  Future<File> _getMetadataFile() async {
    final directory = await getApplicationDocumentsDirectory();

    return File(
      '${directory.path}/$_metadataFileName',
    );
  }

  Future<List<BookModel>> getBooks() async {
    try {
      final file = await _getMetadataFile();

      if (!await file.exists()) {
        return [];
      }

      final jsonText = await file.readAsString();

      if (jsonText.trim().isEmpty) {
        return [];
      }

      final decoded = jsonDecode(jsonText);

      if (decoded is! List) {
        return [];
      }

      return decoded.map((item) {
        final data = Map<String, dynamic>.from(item as Map);

        return BookModel(
          id: data['id']?.toString() ?? '',
          title: data['title']?.toString() ?? 'Untitled Book',
          ageCategory: data['ageCategory']?.toString() ?? '',
          fileType: data['fileType']?.toString() ?? 'pdf',
          fileName: data['fileName']?.toString() ?? '',
          fileUrl: data['fileUrl']?.toString() ?? '',
          uploadedAt: data['uploadedAt'] == null
              ? null
              : DateTime.tryParse(
                  data['uploadedAt'].toString(),
                ),
        );
      }).toList();
    } catch (error) {
      return [];
    }
  }

  Future<void> addBook(BookModel book) async {
    final books = await getBooks();

    books.add(book);

    await _saveBooks(books);
  }

  Future<void> deleteBook(String bookId) async {
    final books = await getBooks();

    books.removeWhere((book) => book.id == bookId);

    await _saveBooks(books);
  }

  Future<void> _saveBooks(List<BookModel> books) async {
    final file = await _getMetadataFile();

    final encodedBooks = books.map((book) {
      return {
        'id': book.id,
        'title': book.title,
        'ageCategory': book.ageCategory,
        'fileType': book.fileType,
        'fileName': book.fileName,
        'fileUrl': book.fileUrl,
        'uploadedAt': book.uploadedAt?.toIso8601String(),
      };
    }).toList();

    await file.writeAsString(
      jsonEncode(encodedBooks),
      flush: true,
    );
  }
}