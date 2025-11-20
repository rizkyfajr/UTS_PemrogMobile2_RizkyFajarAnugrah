enum TaskStatus { belum, proses, selesai }

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.belum:
        return 'Belum';
      case TaskStatus.proses:
        return 'Proses';
      case TaskStatus.selesai:
        return 'Selesai';
    }
  }
}

class Task {
  final String id;
  final String course;
  final String title;
  final DateTime? deadline;
  final TaskStatus status;

  Task({
    required this.id,
    required this.course,
    required this.title,
    this.deadline,
    this.status = TaskStatus.belum,
  });

  Task copyWith({
    String? id,
    String? course,
    String? title,
    DateTime? deadline,
    TaskStatus? status,
  }) {
    return Task(
      id: id ?? this.id,
      course: course ?? this.course,
      title: title ?? this.title,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
    );
  }
}
