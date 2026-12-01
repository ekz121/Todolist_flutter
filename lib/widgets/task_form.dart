import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../constants/colors.dart';
import '../models/task.dart';
import '../utils/date_helper.dart';

class TaskForm extends StatefulWidget {
  final Task? initialTask;
  final ValueChanged<Task> onSubmit;

  const TaskForm({
    super.key,
    this.initialTask,
    required this.onSubmit,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  late DateTime _deadline;
  late String _priority;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.initialTask?.title ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.initialTask?.description ?? '',
    );

    _deadline = widget.initialTask?.deadline ??
        DateHelper.dateOnly(DateTime.now());

    _priority = widget.initialTask?.priority ?? 'Sedang';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateHelper.dateOnly(DateTime.now());
    final selected = DateHelper.dateOnly(_deadline);

    final firstDate = selected.isBefore(today)
        ? selected
        : today;

    final normalLastDate = DateTime(today.year + 10);

    final lastDate = selected.isAfter(normalLastDate)
        ? selected
        : normalLastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('id', 'ID'),
    );

    if (picked != null && mounted) {
      setState(() {
        _deadline = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final task = Task(
      id: widget.initialTask?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      deadline: _deadline,
      priority: _priority,
      isCompleted: widget.initialTask?.isCompleted ?? false,
      createdAt: widget.initialTask?.createdAt ?? DateTime.now(),
    );

    widget.onSubmit(task);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTask != null;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            isEditing ? 'Perbarui tugasmu' : 'Buat tugas baru',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Atur tugas agar kegiatanmu lebih terorganisir.',
            style: TextStyle(
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Judul tugas',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            maxLength: 100,
            decoration: const InputDecoration(
              hintText: 'Contoh: Belajar Flutter',
              prefixIcon: Icon(Icons.title),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Judul tugas wajib diisi';
              }

              return null;
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Deskripsi',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Tuliskan detail tugas...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Deadline',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(
              Icons.calendar_today_outlined,
            ),
            label: Text(
              DateHelper.formatDate(_deadline),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(18),
              alignment: Alignment.centerLeft,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Prioritas',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: ['Rendah', 'Sedang', 'Tinggi']
                .map(
                  (priority) => ChoiceChip(
                    label: Text(priority),
                    selected: _priority == priority,
                    onSelected: (_) {
                      setState(() {
                        _priority = priority;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: Icon(
                isEditing ? Icons.check : Icons.save_outlined,
              ),
              label: Text(
                isEditing
                    ? 'Simpan perubahan'
                    : 'Simpan tugas',
              ),
            ),
          ),
        ],
      ),
    );
  }
}