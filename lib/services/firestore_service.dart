import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<BookModel>> booksStream({
    required String ageCategory,
    required String fileType,
  }) {
    return _db
        .collection('books')
        .where('ageCategory', isEqualTo: ageCategory)
        .where('fileType', isEqualTo: fileType)
        .orderBy('uploadedAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(BookModel.fromFirestore).toList());
  }

  Future<void> addBook(BookModel book) async {
    await _db.collection('books').add(book.toMap());
  }
}
