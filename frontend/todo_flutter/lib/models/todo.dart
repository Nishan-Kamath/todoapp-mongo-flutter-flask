class Todo {
  final String id;
  final String title;
  final String description;
  final bool completed;
  final String? createdAt;

  Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    this.createdAt,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json["id"],
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      completed: json["completed"] ?? false,
      createdAt: json["created_at"],
    );
  }
}