class TaskModel {
  final int? id;
  final String task;
  final bool done;
  final String created;

  TaskModel({
    this.id,
    required this.task,
    required this.done,
    required this.created,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'task': task,
      'done': done ? 1 : 0,
      'created': created,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      task: map['task'],
      done: map['done'] == 1,
      created: map['created'],
    );
  }
}