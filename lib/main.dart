import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  // Lambda passed to a custom higher-order function.
  final demoCount = withStudents<StudentMark, int>(
    [
      StudentMark(name: 'Demo A', assignment: 12, exam: 40),
      StudentMark(name: 'Demo B', assignment: null, exam: 25),
    ],
    (students) => students.where((s) => s.totalScore() >= 50).length,
  );

  // Collection operation in main.
  final labels = [
    StudentMark(name: 'Demo C', assignment: 15, exam: 55),
    StudentMark(name: 'Demo D', assignment: 10, exam: 34),
  ].map((s) => '${s.name}: ${s.gradeLetter()}').toList();

  runApp(GradeCalculatorApp(
    bootstrapNote: 'Demo pass count: $demoCount | ${labels.join(', ')}',
  ));
}

R withStudents<T, R>(List<T> items, R Function(List<T>) operation) {
  return operation(items);
}

class StudentMark {
  final String name;
  final double? assignment;
  final double? exam;

  StudentMark({
    required this.name,
    this.assignment,
    this.exam,
  });

  // Function 1 in data class.
  double totalScore() => (assignment ?? 0) + (exam ?? 0);

  // Function 2 in data class.
  String gradeLetter() {
    final score = totalScore();
    if (score >= 70) return 'A';
    if (score >= 60) return 'B';
    if (score >= 50) return 'C';
    if (score >= 45) return 'D';
    if (score >= 40) return 'E';
    return 'F';
  }
}

// Higher-order function on a list of objects.
List<R> transformStudents<R>(
  List<StudentMark> students,
  R Function(StudentMark student) transformer,
) {
  return students.map(transformer).toList();
}

class GradeCalculatorApp extends StatelessWidget {
  final String bootstrapNote;

  const GradeCalculatorApp({super.key, required this.bootstrapNote});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grade Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: GradeHomePage(bootstrapNote: bootstrapNote),
    );
  }
}

class GradeHomePage extends StatefulWidget {
  final String bootstrapNote;

  const GradeHomePage({super.key, required this.bootstrapNote});

  @override
  State<GradeHomePage> createState() => _GradeHomePageState();
}

class _GradeHomePageState extends State<GradeHomePage> {
  bool _processing = false;
  String _status = 'Upload an Excel mark sheet to generate grades.';

  Future<void> _pickAndProcessExcel() async {
    setState(() {
      _processing = true;
      _status = 'Selecting file...';
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        setState(() {
          _status = 'No file selected.';
          _processing = false;
        });
        return;
      }

      final picked = result.files.single;
      final bytes = picked.bytes ??
          (picked.path != null ? await File(picked.path!).readAsBytes() : null);

      if (bytes == null) {
        setState(() {
          _status = 'Could not read file bytes.';
          _processing = false;
        });
        return;
      }

      setState(() => _status = 'Reading sheet...');
      final students = _readStudentsFromExcel(bytes);

      if (students.isEmpty) {
        setState(() {
          _status = 'No valid student rows found. Use columns: Name, Assignment, Exam.';
          _processing = false;
        });
        return;
      }

      // Collection operation with custom higher-order function result.
      final failedNames = transformStudents<String>(
        students.where((s) => s.totalScore() < 40).toList(),
        (s) => s.name,
      );

      setState(() => _status = 'Generating graded sheet...');
      final generatedFile = await _writeGradedSheet(students);

      await SharePlus.instance.share(
        ShareParams(
          text: 'Generated graded mark sheet.',
          files: [XFile(generatedFile.path)],
        ),
      );

      setState(() {
        _processing = false;
        _status =
            'Done. Students: ${students.length}, Fails(<40): ${failedNames.length}. Saved at: ${generatedFile.path}';
      });
    } catch (e) {
      setState(() {
        _processing = false;
        _status = 'Error: $e';
      });
    }
  }

  List<StudentMark> _readStudentsFromExcel(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) return [];

    final firstSheetName = excel.tables.keys.first;
    final sheet = excel.tables[firstSheetName];
    if (sheet == null || sheet.maxRows <= 1) return [];

    final students = <StudentMark>[];

    for (var i = 1; i < sheet.maxRows; i++) {
      final row = sheet.row(i);

      // Safe calls and null-coalescing (Elvis-like in Dart).
      final rawName = row.isNotEmpty ? row[0].value?.toString().trim() : null;
      final name = (rawName?.isNotEmpty ?? false) ? rawName! : 'Student ${i + 1}';

      final assignment = row.length > 1 ? _toNullableDouble(row[1].value) : null;
      final exam = row.length > 2 ? _toNullableDouble(row[2].value) : null;

      // Edge case: skip rows with no usable score.
      if (assignment == null && exam == null) {
        continue;
      }

      students.add(StudentMark(name: name, assignment: assignment, exam: exam));
    }

    return students;
  }

  double? _toNullableDouble(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    final parsed = double.tryParse(text);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return null;
    }

    return parsed;
  }

  Future<File> _writeGradedSheet(List<StudentMark> students) async {
    final output = Excel.createExcel();
    final sheet = output['Grades'];

    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Assignment'),
      TextCellValue('Exam'),
      TextCellValue('Total'),
      TextCellValue('Grade'),
    ]);

    for (final student in students) {
      final assignmentText = student.assignment?.toString() ?? '';
      final examText = student.exam?.toString() ?? '';

      sheet.appendRow([
        TextCellValue(student.name),
        TextCellValue(assignmentText),
        TextCellValue(examText),
        TextCellValue(student.totalScore().toStringAsFixed(2)),
        TextCellValue(student.gradeLetter()),
      ]);
    }

    final bytes = output.encode();
    if (bytes == null) {
      throw Exception('Failed to encode generated workbook.');
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/graded_marksheet.xlsx');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grade Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.bootstrapNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            const Text(
              'Input format in Excel columns: Name | Assignment | Exam',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _processing ? null : _pickAndProcessExcel,
              icon: const Icon(Icons.upload_file),
              label: Text(_processing ? 'Processing...' : 'Upload Mark Sheet'),
            ),
            const SizedBox(height: 16),
            Text(_status),
          ],
        ),
      ),
    );
  }
}
