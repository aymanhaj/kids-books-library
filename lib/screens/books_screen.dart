import 'package:flutter/material.dart';

import '../models/book_model.dart';
import '../services/firestore_service.dart';
import '../services/local_books_service.dart';
import '../widgets/book_card.dart';
import 'upload_book_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({
    super.key,
    required this.ageCategory,
    required this.fileType,
  });

  final String ageCategory;
  final String fileType;

  @override
  State<BooksScreen> createState() {
    return _BooksScreenState();
  }
}

class _BooksScreenState extends State<BooksScreen> {
  final FirestoreService _firestoreService =
      FirestoreService();

  final LocalBooksService _localBooksService =
      LocalBooksService();

  List<BookModel> _uploadedLocalBooks = [];

  bool _loadingLocalBooks = true;

  @override
  void initState() {
    super.initState();

    _loadLocalBooks();
  }

  Future<void> _loadLocalBooks() async {
    try {
      final books =
          await _localBooksService.getBooks();

      final filteredBooks = books.where((book) {
        return book.ageCategory ==
                widget.ageCategory &&
            book.fileType == widget.fileType;
      }).toList();

      if (!mounted) {
        return;
      }

      setState(() {
        _uploadedLocalBooks = filteredBooks;
        _loadingLocalBooks = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _uploadedLocalBooks = [];
        _loadingLocalBooks = false;
      });
    }
  }

  List<BookModel> _assetBooks() {
    final catalog = [
      {
        'id': 'benny',
        'title': 'Benny’s Big Balloon',
        'ageCategory': '0-4',
        'baseName': 'benny_big_balloon',
      },
      {
        'id': 'luna',
        'title': 'Luna the Little Star',
        'ageCategory': '0-4',
        'baseName': 'luna_the_little_star',
      },
      {
        'id': 'turtle',
        'title': 'The Brave Little Turtle',
        'ageCategory': '4-8',
        'baseName': 'brave_little_turtle',
      },
      {
        'id': 'mia',
        'title': 'Mia and the Magic Garden',
        'ageCategory': '4-8',
        'baseName': 'mia_magic_garden',
      },
      {
        'id': 'leo',
        'title': 'Leo and the Lost Robot',
        'ageCategory': '8-12',
        'baseName': 'leo_lost_robot',
      },
    ];

    final extension =
        widget.fileType == 'pdf'
            ? 'pdf'
            : 'docx';

    return catalog
        .where(
          (item) =>
              item['ageCategory'] ==
              widget.ageCategory,
        )
        .map((item) {
          final fileName =
              '${item['baseName']}.$extension';

          return BookModel(
            id: 'asset-${item['id']}-$extension',
            title: item['title']!,
            ageCategory: item['ageCategory']!,
            fileType: widget.fileType,
            fileName: fileName,
            fileUrl:
                'assets/sample_books/$fileName',
          );
        })
        .toList();
  }

  Future<void> _openUploadScreen() async {
    final uploaded =
        await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UploadBookScreen(
          ageCategory: widget.ageCategory,
          fileType: widget.fileType,
        ),
      ),
    );

    if (uploaded == true) {
      await _loadLocalBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = widget.fileType == 'pdf';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFF),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
        title: Text(
          'Ages ${widget.ageCategory}',
        ),
        actions: [
          Padding(
            padding:
                const EdgeInsets.only(right: 12),
            child: Icon(
              isPdf
                  ? Icons.picture_as_pdf
                  : Icons.description,
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<BookModel>>(
        stream: _firestoreService.booksStream(
          ageCategory: widget.ageCategory,
          fileType: widget.fileType,
        ),
        builder: (context, snapshot) {
          final cloudBooks =
              snapshot.data ?? [];

          final books = [
            ..._assetBooks(),
            ..._uploadedLocalBooks,
            ...cloudBooks,
          ];

          if (_loadingLocalBooks &&
              books.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (books.isEmpty) {
            return const Center(
              child: Text(
                'No books available.',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return Column(
            children: [
              if (snapshot.hasError)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  color: Colors.orange.shade100,
                  child: const Text(
                    'Cloud books are currently unavailable. '
                    'Local books are still displayed.',
                    textAlign: TextAlign.center,
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadLocalBooks,
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.fromLTRB(
                      16,
                      20,
                      16,
                      100,
                    ),
                    itemCount: books.length,
                    separatorBuilder: (_, __) {
                      return const SizedBox(
                        height: 12,
                      );
                    },
                    itemBuilder: (_, index) {
                      return BookCard(
                        book: books[index],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: FilledButton.icon(
          onPressed: _openUploadScreen,
          icon: const Icon(
            Icons.upload_file,
          ),
          label: const Text(
            'Upload Book',
          ),
        ),
      ),
    );
  }
}