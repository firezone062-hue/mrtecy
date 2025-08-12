import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repository.dart';

class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key, required this.patientId});
  final String patientId;

  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  final TextEditingController _controller = TextEditingController();

  void _save() {
    final repo = ref.read(repositoryProvider);
    if (_controller.text.trim().isEmpty) return;
    repo.addNote(patientId: widget.patientId, author: 'Dr. Smith', text: _controller.text.trim());
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Clinical Note')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              minLines: 5,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Note',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Note'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}