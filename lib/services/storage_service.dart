import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../models/book_model.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Dio _dio = Dio();

  bool isAssetBook(BookModel book) {
    return book.fileUrl.startsWith('assets/');
  }

  bool isCloudBook(BookModel book) {
    return book.fileUrl.startsWith('https://') ||
        book.fileUrl.startsWith('http://');
  }

  bool isLocalBook(BookModel book) {
    return book.fileUrl.startsWith('/') ||
        book.fileUrl.startsWith('file://');
  }

  String _cleanLocalPath(String value) {
    return value.replaceFirst('file://', '');
  }

  String _safeFileName(String fileName) {
    return fileName.replaceAll(
      RegExp(r'[^a-zA-Z0-9._-]'),
      '_',
    );
  }

  /*
   * ניסיון העלאה לענן.
   *
   * כאשר Firebase Storage יהיה פעיל,
   * הפונקציה תחזיר Download URL.
   */
  Future<String> uploadBookFile({
    required File file,
    required String ageCategory,
    required String fileType,
    required String fileName,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeName = _safeFileName(fileName);

    final reference = _storage.ref().child(
      'books/$ageCategory/$fileType/${timestamp}_$safeName',
    );

    final metadata = SettableMetadata(
      contentType: fileType == 'pdf'
          ? 'application/pdf'
          : 'application/vnd.openxmlformats-officedocument.'
              'wordprocessingml.document',
      customMetadata: {
        'ageCategory': ageCategory,
        'fileType': fileType,
        'originalName': fileName,
      },
    );

    final uploadTask = await reference.putFile(
      file,
      metadata,
    );

    if (uploadTask.state != TaskState.success) {
      throw Exception('Firebase upload did not complete.');
    }

    return reference.getDownloadURL();
  }

  /*
   * שמירת ספר שהמשתמש בחר בתוך תיקיית האפליקציה.
   */
  Future<String> saveBookLocally({
    required File sourceFile,
    required String ageCategory,
    required String fileType,
    required String fileName,
  }) async {
    if (!await sourceFile.exists()) {
      throw Exception('The selected file does not exist.');
    }

    final appDirectory =
        await getApplicationDocumentsDirectory();

    final destinationDirectory = Directory(
      '${appDirectory.path}/uploaded_books/'
      '$ageCategory/$fileType',
    );

    if (!await destinationDirectory.exists()) {
      await destinationDirectory.create(
        recursive: true,
      );
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeName = _safeFileName(fileName);

    final destinationFile = File(
      '${destinationDirectory.path}/${timestamp}_$safeName',
    );

    await sourceFile.copy(destinationFile.path);

    return destinationFile.path;
  }

  /*
   * המקום שבו נשמר עותק שהורד מ-assets או מהענן.
   */
  Future<File> localFileFor(BookModel book) async {
  if (isLocalBook(book)) {
    return File(
      _cleanLocalPath(book.fileUrl),
    );
  }

  Directory downloadDirectory;

  if (Platform.isAndroid) {
    downloadDirectory = Directory('/storage/emulated/0/Download/KidsBooks');
  } else {
    final appDirectory = await getApplicationDocumentsDirectory();
    downloadDirectory = Directory(
      '${appDirectory.path}/downloaded_books',
    );
  }

  if (!await downloadDirectory.exists()) {
    await downloadDirectory.create(
      recursive: true,
    );
  }

  return File(
    '${downloadDirectory.path}/${_safeFileName(book.fileName)}',
  );
}

  Future<bool> isDownloaded(BookModel book) async {
    final file = await localFileFor(book);

    return file.exists();
  }

  /*
   * הורדת ספר:
   *
   * assets -> העתקה מתוך האפליקציה
   * local  -> הקובץ כבר נמצא במכשיר
   * cloud  -> הורדה עם Dio
   */
  Future<File> downloadBook(
    BookModel book, {
    void Function(int received, int total)? onProgress,
  }) async {
    if (isLocalBook(book)) {
      final localFile = await localFileFor(book);

      if (!await localFile.exists()) {
        throw Exception(
          'The local book file no longer exists.',
        );
      }

      final length = await localFile.length();
      onProgress?.call(length, length);

      return localFile;
    }

    final destinationFile = await localFileFor(book);

    if (isAssetBook(book)) {
      final byteData = await rootBundle.load(
        book.fileUrl,
      );

      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      await destinationFile.writeAsBytes(
        bytes,
        flush: true,
      );

      onProgress?.call(
        bytes.length,
        bytes.length,
      );

      return destinationFile;
    }

    if (isCloudBook(book)) {
      await _dio.download(
        book.fileUrl,
        destinationFile.path,
        onReceiveProgress: onProgress,
      );

      return destinationFile;
    }

    throw Exception(
      'Unsupported book location: ${book.fileUrl}',
    );
  }

  /*
   * פתיחת ספר.
   *
   * אם הוא עדיין לא הורד, מורידים אותו קודם.
   */
  Future<void> openBook(BookModel book) async {
    File file = await localFileFor(book);

    if (!await file.exists()) {
      file = await downloadBook(book);
    }

    if (!await file.exists()) {
      throw Exception(
        'The book file could not be found.',
      );
    }

    final result = await OpenFilex.open(
      file.path,
    );

    if (result.type != ResultType.done) {
      throw Exception(
        'Could not open the file: ${result.message}',
      );
    }
  }
}