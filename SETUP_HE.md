# הוראות הפעלה בעברית

## מה יש בתיקייה

הפרויקט כולל:

- קוד Flutter מלא תחת `lib/`
- חיבור ל-Firebase Storage ו-Firestore
- מסך בחירת גיל וסוג קובץ
- מסך רשימת ספרים
- הורדת ספרים ופתיחה מקומית
- העלאת ספר חדש
- 6 ספרי דוגמה באנגלית גם PDF וגם Word
- קבצי Rules ל-Firebase

## שלבים להפעלה

1. צור פרויקט Flutter חדש:

```bash
flutter create kids_books_library
```

2. העתק את כל התוכן מתוך התיקייה הזו לתוך הפרויקט החדש.

3. התקן Firebase CLI / FlutterFire:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

4. ודא שיש קובץ:

```text
android/app/google-services.json
```

5. התקן dependencies:

```bash
flutter pub get
```

6. הרץ:

```bash
flutter run
```

## הערה חשובה

אי אפשר לתת לך קובץ Firebase אמיתי מוכן, כי הוא שייך לחשבון Firebase שלך. לכן הקוד מוכן, אבל צריך לחבר אותו לפרויקט Firebase שלך.

## Branches מומלצים ל-GitHub

```bash
git init
git add .
git commit -m "Initial Flutter Firebase kids books app"

git checkout -b ui-screens
git checkout main

git checkout -b firebase-setup
git checkout main

git checkout -b upload-feature
git checkout main

git checkout -b download-open-feature
git checkout main
```
