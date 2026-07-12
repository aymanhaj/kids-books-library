# Manual Firebase Seeding Steps

1. Open Firebase Console.
2. Go to Storage.
3. Upload each file from `assets/sample_books` to the matching path:
   - PDF: `books/{age}/pdf/{fileName}`
   - Word: `books/{age}/word/{fileName}`
4. Copy the download URL of each uploaded file.
5. Go to Firestore Database.
6. Create collection: `books`.
7. Add a document for each file with fields:
   - `title` string
   - `ageCategory` string: `0-4`, `4-8`, or `8-12`
   - `fileType` string: `pdf` or `word`
   - `fileName` string
   - `fileUrl` string
   - `uploadedAt` timestamp

You can also upload directly through the app after Firebase is configured.
