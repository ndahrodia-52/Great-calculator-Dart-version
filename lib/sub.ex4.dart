// App idea: Grade calculator for students.
// This data class models the core data we need to compute results.
class StudentGrade {
  final String studentId;
  final String fullName;
  final double? assignmentScore;
  final double? examScore;
  final String? note;

  StudentGrade({
    required this.studentId,
    required this.fullName,
    this.assignmentScore,
    this.examScore,
    this.note,
  });

  // assignmentScore and examScore are nullable because a teacher might not
  // upload all scores yet; missing values are treated as 0 for totals.
  double totalScore() => (assignmentScore ?? 0) + (examScore ?? 0);

  @override
  String toString() {
    return 'StudentGrade(studentId: $studentId, fullName: $fullName, '
        'assignmentScore: $assignmentScore, examScore: $examScore, '
        'note: $note, total: ${totalScore().toStringAsFixed(1)})';
  }
}

void main() {
  final students = [
    StudentGrade(
      studentId: 'STU-001',
      fullName: 'Ada Nwosu',
      assignmentScore: 18.5,
      examScore: 64.0,
      note: 'Submitted all work early',
    ),
    StudentGrade(
      studentId: 'STU-002',
      fullName: 'Musa Bello',
      assignmentScore: null,
      examScore: 51.0,
      // note is nullable because remarks are optional for each student.
      note: null,
    ),
    StudentGrade(
      studentId: 'STU-003',
      fullName: 'Teni Akin',
      assignmentScore: 14.0,
      examScore: null,
      note: 'Exam score pending due to makeup test',
    ),
  ];

  for (final student in students) {
    print(student);
  }
}