import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../models/task.dart';
import '../services/task_storage.dart';
import '../utils/date_helper.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  String _searchQuery = '';
  String _selectedFilter = 'Semua';

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final tasks = await TaskStorage.loadTasks();

      if (!mounted) return;

      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadError = 'Data tugas tidak dapat dibaca.';
        _isLoading = false;
      });
    }
  }

  Future<bool> _saveChanges(List<Task> newTasks) async {
    if (_isSaving || _loadError != null) {
      return false;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await TaskStorage.saveTasks(newTasks);

      if (!mounted) return false;

      setState(() {
        _tasks = newTasks;
      });

      return true;
    } catch (error) {
      if (mounted) {
        _showMessage(
          'Gagal menyimpan perubahan.',
          isError: true,
        );
      }

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? AppColors.danger
            : AppColors.text,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _addTask() async {
    if (_isSaving || _isLoading || _loadError != null) {
      return;
    }

    final task = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    );

    if (task == null || !mounted) return;

    final saved = await _saveChanges([
      ..._tasks,
      task,
    ]);

    if (saved) {
      _showMessage('Tugas berhasil ditambahkan.');
    }
  }

  Future<void> _editTask(Task task) async {
    if (_isSaving) return;

    final updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskScreen(task: task),
      ),
    );

    if (updatedTask == null || !mounted) return;

    final newTasks = _tasks.map((item) {
      return item.id == updatedTask.id
          ? updatedTask
          : item;
    }).toList();

    final saved = await _saveChanges(newTasks);

    if (saved) {
      _showMessage('Tugas berhasil diperbarui.');
    }
  }

  Future<void> _toggleTask(Task task) async {
    if (_isSaving) return;

    final newTasks = _tasks.map((item) {
      if (item.id == task.id) {
        return item.copyWith(
          isCompleted: !item.isCompleted,
        );
      }

      return item;
    }).toList();

    final saved = await _saveChanges(newTasks);

    if (saved) {
      _showMessage(
        task.isCompleted
            ? 'Tugas ditandai belum selesai.'
            : 'Tugas berhasil diselesaikan!',
      );
    }
  }

  Future<void> _deleteTask(Task task) async {
    if (_isSaving) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${task.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final newTasks = _tasks
        .where((item) => item.id != task.id)
        .toList();

    final saved = await _saveChanges(newTasks);

    if (saved) {
      _showMessage('Tugas berhasil dihapus.');
    }
  }

  List<Task> get _filteredTasks {
    final filtered = _tasks.where((task) {
      final query = _searchQuery.toLowerCase().trim();

      final matchesSearch =
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);

      if (!matchesSearch) return false;

      switch (_selectedFilter) {
        case 'Aktif':
          return !task.isCompleted;

        case 'Selesai':
          return task.isCompleted;

        case 'Terlambat':
          return !task.isCompleted &&
              DateHelper.isOverdue(task.deadline);

        default:
          return true;
      }
    }).toList();

    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      return a.deadline.compareTo(b.deadline);
    });

    return filtered;
  }

  Widget _buildStatistics() {
    final total = _tasks.length;

    final completed = _tasks
        .where((task) => task.isCompleted)
        .length;

    final active = total - completed;

    final progress = total == 0
        ? 0.0
        : completed / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6155F5),
            Color(0xFF8176FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Progress tugas',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _statItem('Total', total),
              _statItem('Aktif', active),
              _statItem('Selesai', completed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, int value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari tugas...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
              ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = [
      'Semua',
      'Aktif',
      'Selesai',
      'Terlambat',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: _selectedFilter == filter,
              onSelected: (_) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleTasks = _filteredTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Tasks',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(
              Icons.task_alt,
              color: AppColors.primary,
              size: 30,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _loadError != null
                ? EmptyState(
                    title: 'Gagal memuat data',
                    message: _loadError!,
                    onAdd: null,
                  )
                : Column(
                    children: [
                      if (_isSaving)
                        const LinearProgressIndicator(),
                      Expanded(
                        child: CustomScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  8,
                                  20,
                                  12,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateHelper.today(),
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Halo, Produktif!',
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Kelola tugasmu dan capai target hari ini.',
                                      style: TextStyle(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    _buildStatistics(),
                                    const SizedBox(height: 22),
                                    _buildSearch(),
                                    const SizedBox(height: 14),
                                    _buildFilters(),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        const Text(
                                          'Daftar Tugas',
                                          style: TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '${visibleTasks.length} tugas',
                                          style: const TextStyle(
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (visibleTasks.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: EmptyState(
                                  title: _tasks.isEmpty
                                      ? 'Belum ada tugas'
                                      : 'Tugas tidak ditemukan',
                                  message: _tasks.isEmpty
                                      ? 'Mulai dengan tugas pertamamu.'
                                      : 'Coba ubah pencarian atau filter.',
                                  onAdd: _tasks.isEmpty
                                      ? _addTask
                                      : null,
                                ),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  100,
                                ),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final task = visibleTasks[index];

                                      return TaskCard(
                                        task: task,
                                        onToggle: () => _toggleTask(task),
                                        onEdit: () => _editTask(task),
                                        onDelete: () => _deleteTask(task),
                                      );
                                    },
                                    childCount: visibleTasks.length,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
      floatingActionButton: _loadError != null
          ? FloatingActionButton(
              onPressed: _loadTasks,
              child: const Icon(Icons.refresh),
            )
          : FloatingActionButton.extended(
              onPressed: _isLoading || _isSaving
                  ? null
                  : _addTask,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
    );
  }
}