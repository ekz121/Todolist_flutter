import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../models/task.dart';
import '../widgets/task_form.dart';

class EditTaskScreen extends StatelessWidget {
  final Task task;

  const EditTaskScreen({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Tugas'),
      ),
      body: SafeArea(
        child: TaskForm(
          initialTask: task,
          onSubmit: (Task updatedTask) {
            Navigator.pop(context, updatedTask);
          },
        ),
      ),
    );
  }
}