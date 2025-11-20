import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskForm extends ConsumerStatefulWidget {
  final Task? task;
  const TaskForm({super.key, this.task});

  @override
  ConsumerState<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _courseCtrl;
  late TextEditingController _descCtrl;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _courseCtrl = TextEditingController(text: widget.task?.course ?? '');
    _descCtrl = TextEditingController();
    _from = widget.task?.deadline;
    _to = widget.task?.deadline;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _courseCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ignore: use_build_context_synchronously
  Future<DateTime?> _pickDateTime(BuildContext context, DateTime? initial) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (!mounted) return null;
    if (date == null) return null;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial ?? now));
    if (!mounted) return null;
    if (time == null) return DateTime(date.year, date.month, date.day);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _formatDateTime(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(taskNotifierProvider.notifier);
    final isEdit = widget.task != null;

    // Bottom-sheet friendly container (no Scaffold) so underlying dashboard stays visible
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.82,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 48, height: 6, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(6))),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(radius: 20, backgroundColor: const Color(0xffe9dbff), child: const Icon(Icons.video_call, color: Colors.white)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _titleCtrl,
                              decoration: const InputDecoration(hintText: 'Judul', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                              validator: (v) => (v ?? '').isEmpty ? 'Masukkan judul' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final picked = await _pickDateTime(context, _from);
                                if (picked != null) setState(() => _from = picked);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Dari', style: TextStyle(color: Colors.black54)), const SizedBox(height: 6), Text(_from == null ? 'Pilih' : _formatDateTime(_from))]),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final picked = await _pickDateTime(context, _to);
                                if (picked != null) setState(() => _to = picked);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Sampai', style: TextStyle(color: Colors.black54)), const SizedBox(height: 6), Text(_to == null ? 'Pilih' : _formatDateTime(_to))]),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(hintText: 'Tambahkan deskripsi', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                      const SizedBox(height: 14),
                      const Text('Anggota Tim', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Row(children: [
                        CircleAvatar(radius: 16, backgroundImage: null, child: const Icon(Icons.person, size: 16)),
                        const SizedBox(width: 6),
                        CircleAvatar(radius: 16, backgroundImage: null, child: const Icon(Icons.person, size: 16)),
                        const SizedBox(width: 6),
                        CircleAvatar(radius: 16, backgroundImage: null, child: const Icon(Icons.person, size: 16)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle),
                            child: const Icon(Icons.add, color: Colors.white, size: 18),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: InputDecoration(prefixIcon: const Icon(Icons.location_on), hintText: 'Tambahkan lokasi atau tautan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff6c4bf5), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    final id = widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
                    final t = Task(id: id, title: _titleCtrl.text.trim(), course: _courseCtrl.text.trim(), deadline: _to ?? _from, status: widget.task?.status ?? TaskStatus.belum);
                    if (isEdit) {
                      notifier.updateTask(t);
                    } else {
                      notifier.addTask(t);
                    }
                    Navigator.pop(context);
                  },
                  child: Text(isEdit ? 'Simpan Tugas' : 'Buat Tugas', style: const TextStyle(fontSize: 16)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
