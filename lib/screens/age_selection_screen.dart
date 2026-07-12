import 'package:flutter/material.dart';
import 'books_screen.dart';

class AgeSelectionScreen extends StatelessWidget {
  const AgeSelectionScreen({super.key});

  static const List<_AgeOption> options = [
    _AgeOption(age: '0-4', fileType: 'word', icon: Icons.description, color: Colors.indigo),
    _AgeOption(age: '0-4', fileType: 'pdf', icon: Icons.picture_as_pdf, color: Colors.red),
    _AgeOption(age: '4-8', fileType: 'word', icon: Icons.description, color: Colors.indigo),
    _AgeOption(age: '4-8', fileType: 'pdf', icon: Icons.picture_as_pdf, color: Colors.red),
    _AgeOption(age: '8-12', fileType: 'word', icon: Icons.description, color: Colors.indigo),
    _AgeOption(age: '8-12', fileType: 'pdf', icon: Icons.picture_as_pdf, color: Colors.red),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Choose your\nchild’s age:',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  itemCount: options.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: .86,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    return _AgeCard(option: option);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgeCard extends StatelessWidget {
  const _AgeCard({required this.option});
  final _AgeOption option;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BooksScreen(
              ageCategory: option.age,
              fileType: option.fileType,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.lightBlue.shade100, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.07),
              blurRadius: 12,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: option.color.withOpacity(.12),
              child: Icon(option.icon, size: 40, color: option.color),
            ),
            const SizedBox(height: 12),
            Text(
              'Ages ${option.age}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              option.fileType.toUpperCase(),
              style: TextStyle(
                color: option.color,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgeOption {
  final String age;
  final String fileType;
  final IconData icon;
  final Color color;
  const _AgeOption({required this.age, required this.fileType, required this.icon, required this.color});
}
