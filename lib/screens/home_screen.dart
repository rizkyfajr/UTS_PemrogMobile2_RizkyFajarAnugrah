import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import 'task_form.dart';

Color _dotColor(TaskStatus s) {
  switch (s) {
    case TaskStatus.belum:
      return Colors.orange;
    case TaskStatus.proses:
      return Colors.blue;
    case TaskStatus.selesai:
      return Colors.green;
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(taskNotifierProvider);
    final tasks = state.tasks;

    return Scaffold(
      backgroundColor: const Color(0xfff5f2ff),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Header(),
            ),

            const SizedBox(height: 20),

            // Progress Card Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ProgressCard(tasks: tasks),
            ),

            const SizedBox(height: 20),

            // Date selector
            _HorizontalDateSelector(),

            const SizedBox(height: 8),

            Expanded(
              child: _TaskArea(tasks: tasks),
            ),
          ],
        ),
      ),

      // Floating Add Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff6c4bf5),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (ctx) => const TaskForm(),
          );
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: const Color(0xfff2eaff),
          ),
          child: const Center(
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xffd8c5ff),
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Dashboard Title
        const Text(
          'Dasbor',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const Spacer(),

        // Right Icons
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black.withOpacity(0.05),
              ),
            ],
          ),
          child: const Icon(Icons.notifications_none, size: 22),
        ),

        const SizedBox(width: 12),

        // Search icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black.withOpacity(0.05),
              ),
            ],
          ),
          child: const Icon(Icons.search, size: 22),
        ),
      ],
    );
  }
}

/// ------- PROGRESS CARD -------
class _ProgressCard extends StatelessWidget {
  final List<Task> tasks;
  const _ProgressCard({required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final done = tasks.where((t) => t.status == TaskStatus.selesai).length;
    final percent = total == 0 ? 0.0 : done / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left Card List
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xfff4edff),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progres Tugas Anda',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$total',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (tasks.isEmpty)
                    const Text("Belum ada tugas",
                        style: TextStyle(color: Colors.black54)),

                  for (var i = 0; i < (total > 3 ? 3 : total); i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _dotColor(tasks[i].status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tasks[i].title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (total > 3)
                    Text(
                      "+ ${total - 3} lainnya",
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Right Donut Progress
          Column(
            children: [
              SizedBox(
                width: 86,
                height: 86,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: percent,
                      strokeWidth: 10,
                      backgroundColor: const Color(0xffe8e6ff),
                      color: const Color(0xff6c4bf5),
                    ),
                    Text(
                      '${(percent * 100).toInt()}%',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Progres Tugas Saya",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                "$done dari $total selesai",
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          )
        ],
      ),
    );
  }
}

/// ------- DATE SELECTOR -------
class _HorizontalDateSelector extends StatelessWidget {
  static const List<String> days = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min'
  ];

  const _HorizontalDateSelector();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 7,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final selected = i == 3;

          return Column(
            children: [
              Text(
                days[i],
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? const Color(0xff6c4bf5) : Colors.black54,
                ),
              ),
              const SizedBox(height: 10),
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    selected ? const Color(0xff6c4bf5) : Colors.white,
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 16,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

/// ------- TASK LIST -------
class _TaskArea extends ConsumerWidget {
  final List<Task> tasks;
  const _TaskArea({required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Jika ingin menggunakan asset gambar, pastikan file ada di assets/images/
            // dan sudah didaftarkan di pubspec.yaml
            Image.asset(
              'assets/images/empty_task.png',
              width: 200,
              // Fallback ke icon jika gambar belum ada
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.inbox_outlined, size: 90, color: Colors.grey);
              },
            ),
            const SizedBox(height: 10),
            const Text(
              "Tidak ada tugas tersedia",
              style: TextStyle(color: Colors.grey, fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: tasks.length,
      itemBuilder: (_, i) => _TaskCard(task: tasks[i]),
    );
  }
}

/// ------- TASK CARD -------
class _TaskCard extends ConsumerWidget {
  final Task task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgColor(task.status),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.event, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // avatars (dummy)
          SizedBox(
            height: 34,
            child: Stack(
              children: [
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: 22.0 * i,
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 16),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.access_time, size: 18),
              const SizedBox(width: 6),
              Text(
                task.deadline != null
                    ? "${task.deadline!.day}/${task.deadline!.month} • ${task.deadline!.hour}:${task.deadline!.minute.toString().padLeft(2, '0')}"
                    : "Tidak ada tenggat waktu",
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (ctx) => TaskForm(task: task),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => ref
                    .read(taskNotifierProvider.notifier)
                    .deleteTask(task.id),
              ),
            ],
          )
        ],
      ),
    );
  }

  Color _bgColor(TaskStatus s) {
    switch (s) {
      case TaskStatus.belum:
        return const Color(0xfffff1f6);
      case TaskStatus.proses:
        return const Color(0xffeef7ff);
      case TaskStatus.selesai:
        return const Color(0xffeafff5);
    }
  }
}
