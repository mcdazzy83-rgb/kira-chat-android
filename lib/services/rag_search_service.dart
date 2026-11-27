import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/document_chunk.dart';

class RAGSearchService {
  final List<DocumentChunk> _chunks = [];
  final List<String> _loadedFiles = ["assets/knowledge_base/lymphatic_encyclopedia.json"];
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      final jsonString = await rootBundle.loadString('assets/knowledge_base/lymphatic_encyclopedia.json');
      final List<dynamic> jsonList = jsonDecode(jsonString);

      for (var item in jsonList) {
        _chunks.add(DocumentChunk(
          id: item['id'] ?? '',
          title: item['title'] ?? 'Lymphatic Knowledge',
          content: item['content'] ?? '',
          sourceName: item['sourceName'] ?? 'Bundled Encyclopedia',
        ));
      }
    } catch (_) {}
    _isInitialized = true;
  }

  void addCustomDocumentChunks(String title, String rawText) {
    if (!_loadedFiles.contains(title)) {
      _loadedFiles.add(title);
    }

    final cleanText = rawText.trim();
    if (cleanText.isEmpty) return;

    // Sliding window chunking (approx 400 chars per block)
    final RegExp paragraphSplitter = RegExp(r'\n\s*\n');
    List<String> textBlocks = cleanText.split(paragraphSplitter);

    if (textBlocks.length == 1 && cleanText.length > 500) {
      textBlocks = [];
      for (int i = 0; i < cleanText.length; i += 400) {
        int end = (i + 400 < cleanText.length) ? i + 400 : cleanText.length;
        textBlocks.add(cleanText.substring(i, end));
      }
    }

    int chunkIdx = 0;
    for (var block in textBlocks) {
      final b = block.trim();
      if (b.length > 15) {
        _chunks.add(DocumentChunk(
          id: 'doc_' + DateTime.now().millisecondsSinceEpoch.toString() + '_' + chunkIdx.toString(),
          title: title,
          content: b,
          sourceName: 'Attached: ' + title,
        ));
        chunkIdx++;
      }
    }
  }

  void removeFile(String title) {
    _loadedFiles.remove(title);
    _chunks.removeWhere((chunk) => chunk.title == title || chunk.sourceName == 'Attached: ' + title);
  }

  List<DocumentChunk> searchRelevantChunks(String query, {int topK = 3}) {
    if (!_isInitialized || _chunks.isEmpty) return [];
    final terms = query.toLowerCase().split(RegExp(r'\s+')).where((t) => t.length > 2).toList();
    if (terms.isEmpty) return _chunks.take(topK).toList();

    final scored = <MapEntry<DocumentChunk, double>>[];
    for (var chunk in _chunks) {
      double score = 0.0;
      final contentLower = chunk.content.toLowerCase();
      final titleLower = chunk.title.toLowerCase();

      for (var term in terms) {
        if (titleLower.contains(term)) score += 3.5;
        if (contentLower.contains(term)) score += 1.2;
      }
      if (score > 0) scored.add(MapEntry(chunk, score));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).take(topK).toList();
  }

  int get totalChunks => _chunks.length;
  List<String> get loadedFiles => List.unmodifiable(_loadedFiles);
}
