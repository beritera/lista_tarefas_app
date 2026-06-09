import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskRepository repository = TaskRepository();

  final TextEditingController taskController = TextEditingController();
  final TextEditingController searchIdController = TextEditingController();

  List<TaskModel> tasks = [];
  TaskModel? searchedTask;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    final result = await repository.getAll();

    setState(() {
      tasks = result;
    });
  }

  Future<void> createTask() async {
    final text = taskController.text.trim();

    if (text.isEmpty) return;

    final task = TaskModel(
      task: text,
      done: false,
      created: DateTime.now().toIso8601String(),
    );

    await repository.create(task);

    taskController.clear();
    await loadTasks();
  }

  Future<void> updateTask(TaskModel task) async {
    final updatedTask = TaskModel(
      id: task.id,
      task: task.task,
      done: !task.done,
      created: task.created,
    );

    await repository.update(updatedTask);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await repository.delete(id);
    await loadTasks();
  }

  Future<void> searchTaskById() async {
    final id = int.tryParse(searchIdController.text);

    if (id == null) return;

    final result = await repository.getById(id);

    setState(() {
      searchedTask = result;
    });
  }

  @override
  void dispose() {
    taskController.dispose();
    searchIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tarefas'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: taskController,
              decoration: const InputDecoration(
                labelText: 'Digite uma tarefa',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: createTask,
                child: const Text('Criar tarefa'),
              ),
            ),

            const Divider(height: 30),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Buscar por ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: searchTaskById,
                  child: const Text('Buscar'),
                ),
              ],
            ),

            if (searchedTask != null)
              Card(
                child: ListTile(
                  title: Text(searchedTask!.task),
                  subtitle: Text(
                    'ID: ${searchedTask!.id} | Concluída: ${searchedTask!.done ? "Sim" : "Não"}',
                  ),
                ),
              ),

            const Divider(height: 30),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Todas as tarefas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                      child: Text('Nenhuma tarefa cadastrada'),
                    )
                  : ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];

                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: task.done,
                              onChanged: (_) => updateTask(task),
                            ),
                            title: Text(
                              task.task,
                              style: TextStyle(
                                decoration: task.done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              'ID: ${task.id} | Criada em: ${task.created}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteTask(task.id!),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}