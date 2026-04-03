class Task {
  final int? id;
  final String title;
  final String category;
  final String priority;
  final String? dueDate;
  final int isDone;

  Task({
    this.id,
    required this.title,
    required this.category,
    required this.priority,
    this.dueDate,
    this.isDone = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'priority': priority,
      'dueDate': dueDate,
      'isDone': isDone,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      priority: map['priority'],
      dueDate: map['dueDate'],
      isDone: map['isDone'],
    );
  }
}