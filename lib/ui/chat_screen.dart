import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';
import '../services/ai_engine_service.dart';
import '../services/rag_search_service.dart';
import 'settings_dialog.dart';
import 'file_manager_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final RAGSearchService _ragService = RAGSearchService();
  final AIEngineService _aiService = AIEngineService();

  AIMode _currentMode = AIMode.kiloAI;
  bool _enableWebAccess = true;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    await _ragService.initialize();
    final prefs = await SharedPreferences.getInstance();

    final savedModeIdx = prefs.getInt('ai_mode_index') ?? 0;
    final savedWeb = prefs.getBool('enable_web_access') ?? true;

    setState(() {
      _currentMode = AIMode.values[savedModeIdx.clamp(0, AIMode.values.length - 1)];
      _enableWebAccess = savedWeb;

      _messages.add(ChatMessage(
        id: 'welcome',
        text: "Welcome to **Kira Chat!**\n\nYour mobile AI assistant pre-configured with the **Human Lymphatic System Knowledge Base** and **Kilo AI Base Engine**.\n\n• Tap 📎 to **Add Files**\n• Tap 🌐 to toggle **Live Web Access**\n• Tap ⚙️ for **Settings & AI Modes**",
        sender: MessageSender.ai,
        timestamp: DateTime.now(),
      ));
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isGenerating) return;

    if (presetText == null) {
      _inputController.clear();
    }

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isGenerating = true;
    });
    _scrollToBottom();

    final chunks = _ragService.searchRelevantChunks(text);
    final contextText = chunks.map((c) => "[" + c.sourceName + "]: " + c.content).join("\n\n");
    final sourcesNames = chunks.map((c) => c.sourceName).toSet().toList();

    final response = await _aiService.generateResponse(
      prompt: text,
      contextChunks: contextText,
      enableWebAccess: _enableWebAccess,
      mode: _currentMode,
    );

    final aiMsg = ChatMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      text: response,
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      sourcesUsed: sourcesNames,
      isWebSearchUsed: _enableWebAccess,
    );

    setState(() {
      _messages.add(aiMsg);
      _isGenerating = false;
    });
    _scrollToBottom();
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _messages.add(ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: "Chat cleared. Ask **Kira Chat!** a new question!",
        sender: MessageSender.system,
        timestamp: DateTime.now(),
      ));
    });
  }

  void _openSettings() {
    showDialog(
      context: context,
      builder: (_) => SettingsDialog(
        currentMode: _currentMode,
        enableWebAccess: _enableWebAccess,
        onSettingsSaved: (mode, web) {
          setState(() {
            _currentMode = mode;
            _enableWebAccess = web;
          });
        },
      ),
    );
  }

  void _openFileManager() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FileManagerSheet(
        totalIndexedChunks: _ragService.totalChunks,
        loadedFiles: _ragService.loadedFiles,
        onFileImported: (title, content) {
          _ragService.addCustomDocumentChunks(title, content);
          setState(() {});
        },
        onFileRemoved: (title) {
          _ragService.removeFile(title);
          setState(() {});
        },
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Copied message to clipboard!"), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2C),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.bolt, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Kira Chat!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text(_getModeBadge(), style: const TextStyle(color: Color(0xFF00B894), fontSize: 11)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_enableWebAccess ? Icons.language : Icons.language_outlined, color: _enableWebAccess ? const Color(0xFF00B894) : Colors.white38),
            onPressed: () async {
              final newWeb = !_enableWebAccess;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('enable_web_access', newWeb);
              setState(() => _enableWebAccess = newWeb);
            },
            tooltip: "Toggle Web Access",
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            color: const Color(0xFF1E1E2C),
            onSelected: (val) {
              if (val == 'settings') _openSettings();
              if (val == 'clear') _clearChat();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'settings', child: Row(children: [Icon(Icons.tune, color: Color(0xFF6C5CE7), size: 18), SizedBox(width: 8), Text("Settings", style: TextStyle(color: Colors.white))])),
              const PopupMenuItem(value: 'clear', child: Row(children: [Icon(Icons.delete_sweep, color: Colors.redAccent, size: 18), SizedBox(width: 8), Text("Clear Chat", style: TextStyle(color: Colors.white))])),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg.sender == MessageSender.user;
                final isSystem = msg.sender == MessageSender.system;

                if (isSystem) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    child: Text(msg.text, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  );
                }

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: GestureDetector(
                    onLongPress: () => _copyToClipboard(msg.text),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(14),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF6C5CE7) : const Color(0xFF1E1E2C),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(isUser ? 18 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 18),
                        ),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MarkdownBody(
                            data: msg.text,
                            styleSheet: MarkdownStyleSheet(
                              p: TextStyle(color: isUser ? Colors.white : const Color(0xFFE0E0E0), fontSize: 14, height: 1.4),
                              strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (msg.sourcesUsed != null && msg.sourcesUsed!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              children: msg.sourcesUsed!.map((s) => Chip(
                                label: Text(s, style: const TextStyle(color: Color(0xFFA29BFE), fontSize: 10)),
                                backgroundColor: const Color(0xFF2D2D44),
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                              )).toList(),
                            )
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isGenerating)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Color(0xFF6C5CE7), strokeWidth: 2)),
                  SizedBox(width: 10),
                  Text("Kira Chat! is thinking...", style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E2C),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Color(0xFF00B894)),
                  onPressed: _openFileManager,
                  tooltip: "Add Files",
                ),
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: "Ask Kira Chat! or search web...",
                      hintStyle: TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Color(0xFF6C5CE7), shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_upward, color: Colors.white, size: 18),
                  ),
                  onPressed: () => _sendMessage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getModeBadge() {
    switch (_currentMode) {
      case AIMode.kiloAI:
        return "Kilo AI Base Engine";
      case AIMode.cloudAPI:
        return "Cloud API Mode";
      case AIMode.localGGUF:
        return "Offline GGUF Mode";
    }
  }
}
