import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String ageCategory; // 0-4, 4-8, 8-12
  final String fileType; // pdf or word
  final String fileName;
  final String fileUrl;
  final DateTime? uploadedAt;

  BookModel({
    required this.id,
    required this.title,
    required this.ageCategory,
    required this.fileType,
    required this.fileName,
    required this.fileUrl,
    this.uploadedAt,
  });

  factory BookModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final timestamp = data['uploadedAt'];
    return BookModel(
      id: doc.id,
      title: data['title'] ?? 'Untitled Book',
      ageCategory: data['ageCategory'] ?? '',
      fileType: data['fileType'] ?? 'pdf',
      fileName: data['fileName'] ?? '${doc.id}.pdf',
      fileUrl: data['fileUrl'] ?? '',
      uploadedAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'ageCategory': ageCategory,
      'fileType': fileType,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'uploadedAt': FieldValue.serverTimestamp(),
    };
  }
}
