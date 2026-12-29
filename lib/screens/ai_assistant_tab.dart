import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/plant_model.dart';
import '../providers/ai_provider.dart';
import '../providers/plant_provider.dart';

class AIAssistantTab extends StatefulWidget {
  const AIAssistantTab({
    super.key,
    this.initialFocusPlant,
  });

  final PlantModel? initialFocusPlant;

  @override
  State<AIAssistantTab> createState() => _AIAssistantTabState();
}

class _AIAssistantTabState extends State<AIAssistantTab> {
  final _questionController = TextEditingController();
  final _scrollController = ScrollController();
  int? _selectedPlantId;

  @override
  void initState() {
    super.initState();
    _selectedPlantId = widget.initialFocusPlant?.id;
  }

  @override
  void didUpdateWidget(covariant AIAssistantTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFocusPlant?.id != oldWidget.initialFocusPlant?.id &&
        widget.initialFocusPlant != null) {
      _selectedPlantId = widget.initialFocusPlant!.id;
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? overrideText]) async {
    final text = (overrideText ?? _questionController.text).trim();
    if (text.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ketik pertanyaan minimal 3 karakter.'),
        ),
      );
      return;
    }

    if (overrideText == null) {
      _questionController.clear();
    }
    FocusScope.of(context).unfocus();

    await context
        .read<AIProvider>()
        .askAssistant(text, plantId: _selectedPlantId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final aiProvider = context.watch<AIProvider>();
    final plants = context.watch<PlantProvider>().plants;

    final validSelectedId = plants.any((p) => p.id == _selectedPlantId)
        ? _selectedPlantId
        : null;

    final lastBotPrompts = aiProvider.messages
        .lastWhere(
          (m) => !m.isUser && m.suggestedPrompts.isNotEmpty,
          orElse: () => aiProvider.messages.first,
        )
        .suggestedPrompts;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F0EA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF2F6649),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Asisten Kebun AI',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E2822),
                          ),
                        ),
                        Text(
                          'Konsultasi perawatan berdasarkan data kebunmu',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5F6B64),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reset Percakapan',
                    onPressed: aiProvider.isSending
                        ? null
                        : () => aiProvider.clearChat(),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),
            if (plants.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: DropdownButtonFormField<int?>(
                  initialValue: validSelectedId,
                  decoration: InputDecoration(
                    labelText: 'Konteks Tanaman',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E9E5)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E9E5)),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Seluruh Kebun Saya'),
                    ),
                    ...plants.map(
                      (p) => DropdownMenuItem<int?>(
                        value: p.id,
                        child: Text('${p.namaTanaman} (${p.jenisTanaman})'),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedPlantId = val),
                ),
              ),
            if (validSelectedId != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Fokus aktif: ${plants.firstWhere((p) => p.id == validSelectedId).namaTanaman}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2F6649),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                itemCount: aiProvider.messages.length +
                    (aiProvider.isSending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= aiProvider.messages.length) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E9E5)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF2F6649),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Sedang menganalisis...',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF5F6B64),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final msg = aiProvider.messages[index];
                  return Align(
                    alignment: msg.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.82,
                      ),
                      decoration: BoxDecoration(
                        color:
                            msg.isUser ? const Color(0xFF2F6649) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: msg.isUser
                            ? null
                            : Border.all(color: const Color(0xFFE5E9E5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg.text,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: msg.isUser
                                  ? Colors.white
                                  : const Color(0xFF1E2822),
                            ),
                          ),
                          if (!msg.isUser && msg.source != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              msg.source == 'gemini-ai'
                                  ? 'Gemini AI'
                                  : 'Smart Botanical Engine',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF7B8780),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (lastBotPrompts.isNotEmpty)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: lastBotPrompts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final prompt = lastBotPrompts[index];
                    return ActionChip(
                      label: Text(
                        prompt,
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: const Color(0xFFE7F0EA),
                      side: BorderSide.none,
                      onPressed:
                          aiProvider.isSending ? null : () => _send(prompt),
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _questionController,
                      enabled: !aiProvider.isSending,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Tanya soal perawatan tanaman...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E9E5)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E9E5)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: Color(0xFF2F6649)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: aiProvider.isSending ? null : () => _send(),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2F6649),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(50, 48),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Icon(Icons.send_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
