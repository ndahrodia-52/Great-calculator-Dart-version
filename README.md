# Grade Calculator (Flutter/Dart)

This is a simple Android-ready Flutter app that:
- Lets a teacher upload an Excel (`.xlsx`) mark sheet.
- Reads `Name | Assignment | Exam` columns.
- Handles nullable grade inputs safely.
- Generates a new graded Excel sheet with `Total` and `Grade`.
- Opens the share sheet so the new mark sheet can be saved/shared.

## Setup

1. Install Flutter SDK.
2. In this project folder, run:

```bash
flutter pub get
flutter run
```

## Input Excel format

First row must be headers:

`Name | Assignment | Exam`

Rows can contain empty `Assignment` or `Exam` cells. Empty values are treated as `null` and safely handled.
