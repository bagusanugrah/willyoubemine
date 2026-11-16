import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/supabase_service.dart';
import '../widgets/responsive_layout.dart';

class QuestionEditorScreen extends StatefulWidget {
  final String sessionId;
  final Question? question;
  final List<Question> existingQuestions;

  const QuestionEditorScreen({
    super.key,
    required this.sessionId,
    this.question,
    required this.existingQuestions,
  });

  @override
  State<QuestionEditorScreen> createState() => _QuestionEditorScreenState();
}

class _QuestionEditorScreenState extends State<QuestionEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabaseService = SupabaseService();

  late TextEditingController _questionTextController;
  late TextEditingController _orderIndexController;
  late TextEditingController _textEndingController;

  String _type = 'choice';
  String _textNextAction = 'ending';
  String? _textTargetQuestionId;
  bool _isFirst = false;
  bool _isSaving = false;

  List<_OptionEditingItem> _options = [];

  @override
  void initState() {
    super.initState();
    final q = widget.question;

    _questionTextController = TextEditingController(text: q?.questionText ?? '');
    _orderIndexController =
        TextEditingController(text: (q?.orderIndex ?? (widget.existingQuestions.length + 1)).toString());
    _textEndingController = TextEditingController(text: q?.endingText ?? '');

    _type = q?.type ?? 'choice';
    _textNextAction = q?.nextAction ?? 'ending';
    _textTargetQuestionId = q?.targetQuestionId;
    _isFirst = q?.isFirst ?? false;

    if (q != null && q.options.isNotEmpty) {
      _options = q.options.map((opt) {
        return _OptionEditingItem(
          id: opt.id,
          textController: TextEditingController(text: opt.text),
          nextAction: opt.nextAction,
          targetQuestionId: opt.targetQuestionId,
          endingTextController: TextEditingController(text: opt.endingText ?? ''),
        );
      }).toList();
    } else if (_type == 'choice') {
      _options = [
        _OptionEditingItem(
          id: 'opt_${DateTime.now().millisecondsSinceEpoch}_1',
          textController: TextEditingController(text: 'Iya ❤️'),
          nextAction: 'ending',
          endingTextController:
              TextEditingController(text: 'Makasih mau jadi pacar aku :)'),
        ),
        _OptionEditingItem(
          id: 'opt_${DateTime.now().millisecondsSinceEpoch}_2',
          textController: TextEditingController(text: 'Engga'),
          nextAction: 'ending',
          endingTextController:
              TextEditingController(text: 'Meskipun sedih, aku hargain keputusan kamu :)'),
        ),
      ];
    }
  }

  @override
  void dispose() {
    _questionTextController.dispose();
    _orderIndexController.dispose();
    _textEndingController.dispose();
    for (var opt in _options) {
      opt.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    setState(() {
      _options.add(
        _OptionEditingItem(
          id: 'opt_${DateTime.now().millisecondsSinceEpoch}_${_options.length}',
          textController: TextEditingController(),
          nextAction: 'ending',
          endingTextController: TextEditingController(),
        ),
      );
    });
  }

  void _removeOption(int index) {
    if (_options.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal harus ada 1 pilihan jawaban!')),
      );
      return;
    }
    setState(() {
      final removed = _options.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_type == 'choice' && _options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harus menambahkan minimal 1 pilihan!')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final order = int.tryParse(_orderIndexController.text.trim()) ?? 1;

    final questionToSave = Question(
      id: widget.question?.id ?? '',
      sessionId: widget.sessionId,
      orderIndex: order,
      questionText: _questionTextController.text.trim(),
      type: _type,
      isFirst: _isFirst,
      options: _type == 'choice'
          ? _options.map((opt) {
              return QuestionOption(
                id: opt.id,
                text: opt.textController.text.trim(),
                nextAction: opt.nextAction,
                targetQuestionId:
                    opt.nextAction == 'question' ? opt.targetQuestionId : null,
                endingText: opt.nextAction == 'ending'
                    ? opt.endingTextController.text.trim()
                    : null,
              );
            }).toList()
          : [],
      nextAction: _type == 'text' ? _textNextAction : 'ending',
      targetQuestionId:
          (_type == 'text' && _textNextAction == 'question')
              ? _textTargetQuestionId
              : null,
      endingText:
          (_type == 'text' && _textNextAction == 'ending')
              ? _textEndingController.text.trim()
              : null,
    );

    final success = await _supabaseService.saveQuestion(questionToSave);

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan pertanyaan. Periksa koneksi Supabase.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final otherQuestions = widget.existingQuestions
        .where((q) => widget.question == null || q.id != widget.question!.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.question == null ? 'Tambah Pertanyaan' : 'Edit Pertanyaan'),
        actions: [
          IconButton(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            tooltip: 'Simpan',
          ),
        ],
      ),
      body: ResponsiveLayout(
        maxWidth: 720,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerHighest.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _orderIndexController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Urutan #',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.format_list_numbered_rounded),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Harus diisi';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: CheckboxListTile(
                              value: _isFirst,
                              onChanged: (val) => setState(() => _isFirst = val ?? false),
                              title: const Text('Pertanyaan Pertama', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              subtitle: const Text('Mulai pertama dari sini', style: TextStyle(fontSize: 11)),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _questionTextController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Teks Pertanyaan',
                          hintText: 'Contoh: Mau ga jadi pacar aku? ❤️',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Teks pertanyaan tidak boleh kosong!';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Tipe Pertanyaan:',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment<String>(
                            value: 'choice',
                            label: Text('Pilihan Ganda'),
                            icon: Icon(Icons.radio_button_checked_rounded),
                          ),
                          ButtonSegment<String>(
                            value: 'text',
                            label: Text('Isian Bebas (Teks)'),
                            icon: Icon(Icons.edit_note_rounded),
                          ),
                        ],
                        selected: {_type},
                        onSelectionChanged: (Set<String> newSelection) {
                          setState(() {
                            _type = newSelection.first;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ==========================================
              // SECTION: CHOICE OPTIONS & BRANCHING
              // ==========================================
              if (_type == 'choice') ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilihan Jawaban & Percabangan Alur',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _addOption,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Tambah Opsi'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                ...List.generate(_options.length, (index) {
                  final opt = _options[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: colorScheme.primaryContainer,
                                child: Text(
                                  String.fromCharCode(65 + index),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Pilihan ${index + 1}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _removeOption(index),
                                tooltip: 'Hapus opsi ini',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          TextFormField(
                            controller: opt.textController,
                            decoration: const InputDecoration(
                              labelText: 'Teks Pilihan',
                              hintText: 'Contoh: Iya, aku mau! ❤️',
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Teks pilihan tidak boleh kosong';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            value: opt.nextAction,
                            decoration: const InputDecoration(
                              labelText: 'Jika dia memilih ini, arahkan ke:',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'ending',
                                child: Row(
                                  children: [
                                    Icon(Icons.flag_rounded, size: 18, color: Colors.purple),
                                    SizedBox(width: 8),
                                    Text('Halaman Akhir (Selesai)'),
                                  ],
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'question',
                                child: Row(
                                  children: [
                                    Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('Pertanyaan Tertentu'),
                                  ],
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              setState(() {
                                opt.nextAction = val ?? 'ending';
                              });
                            },
                          ),
                          const SizedBox(height: 12),

                          if (opt.nextAction == 'question') ...[
                            if (otherQuestions.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'Belum ada pertanyaan lain di sesi ini untuk dijadikan tujuan percabangan.',
                                  style: TextStyle(color: Colors.orange, fontSize: 12),
                                ),
                              )
                            else
                              DropdownButtonFormField<String>(
                                value: otherQuestions.any((q) => q.id == opt.targetQuestionId)
                                    ? opt.targetQuestionId
                                    : null,
                                decoration: const InputDecoration(
                                  labelText: 'Pilih Pertanyaan Tujuan:',
                                  border: OutlineInputBorder(),
                                ),
                                items: otherQuestions.map((q) {
                                  return DropdownMenuItem<String>(
                                    value: q.id,
                                    child: Text(
                                      '#${q.orderIndex}: ${q.questionText.length > 35 ? '${q.questionText.substring(0, 35)}...' : q.questionText}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    opt.targetQuestionId = val;
                                  });
                                },
                                validator: (val) {
                                  if (opt.nextAction == 'question' && (val == null || val.isEmpty)) {
                                    return 'Pilih pertanyaan tujuan!';
                                  }
                                  return null;
                                },
                              ),
                          ],

                          if (opt.nextAction == 'ending') ...[
                            TextFormField(
                              controller: opt.endingTextController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Pesan Romantis di Halaman Akhir:',
                                hintText: 'Contoh: Makasih mau jadi pacar aku :)',
                                border: OutlineInputBorder(),
                                alignLabelWithHint: true,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],

              // ==========================================
              // SECTION: TEXT (ISIAN) BRANCHING
              // ==========================================
              if (_type == 'text') ...[
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerHighest.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Setelah Mengisi Jawaban Ini, Arahkan Ke:',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: _textNextAction,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'ending',
                              child: Text('Halaman Akhir (Selesai)'),
                            ),
                            DropdownMenuItem(
                              value: 'question',
                              child: Text('Pertanyaan Tertentu'),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _textNextAction = val ?? 'ending';
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        if (_textNextAction == 'question') ...[
                          if (otherQuestions.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Belum ada pertanyaan lain di sesi ini untuk dijadikan tujuan percabangan.',
                                style: TextStyle(color: Colors.orange, fontSize: 12),
                              ),
                            )
                          else
                            DropdownButtonFormField<String>(
                              value: otherQuestions.any((q) => q.id == _textTargetQuestionId)
                                  ? _textTargetQuestionId
                                  : null,
                              decoration: const InputDecoration(
                                labelText: 'Pilih Pertanyaan Tujuan:',
                                border: OutlineInputBorder(),
                              ),
                              items: otherQuestions.map((q) {
                                return DropdownMenuItem<String>(
                                  value: q.id,
                                  child: Text(
                                    '#${q.orderIndex}: ${q.questionText.length > 35 ? '${q.questionText.substring(0, 35)}...' : q.questionText}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _textTargetQuestionId = val;
                                });
                              },
                              validator: (val) {
                                if (_textNextAction == 'question' && (val == null || val.isEmpty)) {
                                  return 'Pilih pertanyaan tujuan!';
                                }
                                return null;
                              },
                            ),
                        ],

                        if (_textNextAction == 'ending') ...[
                          TextFormField(
                            controller: _textEndingController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Pesan di Halaman Akhir:',
                              hintText:
                                  'Contoh: Ya meskipun aku sakit hati karena kamu nolak aku, tapi aku hargain keputusan kamu.',
                              border: OutlineInputBorder(),
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),

              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(
                  _isSaving ? 'Menyimpan...' : 'Simpan Pertanyaan',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionEditingItem {
  final String id;
  final TextEditingController textController;
  String nextAction;
  String? targetQuestionId;
  final TextEditingController endingTextController;

  _OptionEditingItem({
    required this.id,
    required this.textController,
    required this.nextAction,
    this.targetQuestionId,
    required this.endingTextController,
  });

  void dispose() {
    textController.dispose();
    endingTextController.dispose();
  }
}
