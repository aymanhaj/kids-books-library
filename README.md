# Kids Books Library - Flutter + Firebase
# ayman
A Flutter Android application for uploading, downloading, and opening AI-generated children’s books.

## Features

- Choose child age category: Ages 0-4, Ages 4-8, Ages 8-12.
- Choose file type: PDF or Word.
- Show books from Firebase Firestore.
- Download books from Firebase Storage.
- Open downloaded books from local device storage.
- Upload a new book file to Firebase Storage and save its metadata in Firestore.
- Includes 6 AI-written sample stories in both PDF and DOCX formats.

## Firebase Structure

### Firestore collection

Collection name: `books`

Each document should look like this:

```json
{
  "title": "Luna the Little Star",
  "ageCategory": "0-4",
  "fileType": "pdf",
  "fileName": "luna_the_little_star.pdf",
  "fileUrl": "https://firebasestorage.googleapis.com/...",
  "uploadedAt": "server timestamp"
}
```

### Storage path

```text
books/{ageCategory}/{fileType}/{fileName}
```

Examples:

```text
books/0-4/pdf/luna_the_little_star.pdf
books/4-8/word/mia_magic_garden.docx
```

## How to run

1. Install Flutter.
2. Create a new Flutter project if needed:

```bash
flutter create kids_books_library
```

3. Copy the files from this folder into your Flutter project.
4. Add Firebase to the project:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

5. Put your Android `google-services.json` inside:

```text
android/app/google-services.json
```

6. Install dependencies:

```bash
flutter pub get
```

7. Run:

```bash
flutter run
```

## Firebase rules for class demo

Rules are included in:

```text
firestore/firestore.rules
firestore/storage.rules
```

These rules are open for a course demo. For a real app, add Firebase Authentication and restrict write access.

## Uploading sample books

The folder `assets/sample_books` contains ready sample books:

- `luna_the_little_star.pdf` / `.docx`
- `benny_big_balloon.pdf` / `.docx`
- `brave_little_turtle.pdf` / `.docx`
- `mia_magic_garden.pdf` / `.docx`
- `secret_library_oak_town.pdf` / `.docx`
- `leo_lost_robot.pdf` / `.docx`

You can upload them manually using the app's **Upload Book** button.

Recommended mapping:

| Age | Books |
|---|---|
| 0-4 | Luna the Little Star, Benny’s Big Balloon |
| 4-8 | The Brave Little Turtle, Mia and the Magic Garden |
| 8-12 | The Secret Library of Oak Town, Leo and the Lost Robot |

## GitHub branches

Use branches like this:

```bash
git checkout -b firebase-setup
git checkout -b ui-screens
git checkout -b upload-feature
git checkout -b download-open-feature
```

Merge them into `main` when each feature is done.

## Notes

The app uses Flutter only for the client side. The actual Firebase project must be created from your own Firebase account, because Firebase config files are private to your project.
