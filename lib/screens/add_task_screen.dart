import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../models/task.dart';
import '../widgets/task_form.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tambah Tugas'),
      ),
      body: SafeArea(
        child: TaskForm(
          onSubmit: (Task task) {
            Navigator.pop(context, task);
          },
        ),
      ),
    );
  }
}