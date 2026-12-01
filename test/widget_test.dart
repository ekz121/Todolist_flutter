import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todolist_flutter/main.dart';
import 'package:todolist_flutter/models/task.dart';
import 'package:todolist_flutter/services/task_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID', null);
  });

  test('Model Task dapat dikonversi menjadi JSON', () {
    final task = Task(
      id: 'test-001',
      title: 'Belajar Flutter',
      description: 'Membuat aplikasi mobile',
      deadline: DateTime(2027, 1, 5),
      createdAt: DateTime(2026, 12, 2),
    );

    final restored = Task.fromJson(task.toJson());

    expect(restored.id, task.id);
    expect(restored.title, task.title);
    expect(restored.deadline, task.deadline);
    expect(restored.isCompleted, false);
  });

  test('Data tugas dapat disimpan dan dibaca kembali', () async {
    final task = Task(
      id: 'test-002',
      title: 'Tugas Mobile',
      description: '',
      deadline: DateTime(2027, 1, 5),
      createdAt: DateTime.now(),
    );

    await TaskStorage.saveTasks([task]);

    final tasks = await TaskStorage.loadTasks();

    expect(tasks.length, 1);
    expect(tasks.first.title, 'Tugas Mobile');
  });

  testWidgets('Aplikasi menampilkan halaman utama', (tester) async {
    await tester.pumpWidget(const TodoListApp());

    await tester.pumpAndSettle();

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Belum ada tugas'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}