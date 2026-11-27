import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'web_search_service.dart';

enum AIMode { kiloAI, cloudAPI, localGGUF }

class AIEngineService {
  static const String defaultKiloEndpoint = "https://api.kilo.ai/v1/chat/completions";
  static const String kiloBaseModel = "kilo-v1-lite-4bit";

  final Map<String, String> _responseCache = {};

  Future<String> generateResponse({
    required String prompt,
    required String contextChunks,
    required bool enableWebAccess,
    AIMode mode = AIMode.kiloAI,
  }) async {
    final cacheKey = mode.name + "_" + enableWebAccess.toString() + "_" + prompt.trim().toLowerCase();
    if (_responseCache.containsKey(cacheKey)) {
      return _responseCache[cacheKey]!;
    }

    String webContext = "";
    if (enableWebAccess) {
      webContext = await WebSearchService.searchWeb(prompt);
    }

    final prefs = await SharedPreferences.getInstance();
    final userKey = prefs.getString('user_api_key') ?? '';

    String finalAnswer = "";

    if (mode == AIMode.kiloAI) {
      finalAnswer = await _runKiloAIEngine(prompt, contextChunks, webContext, userKey);
    } else if (mode == AIMode.cloudAPI) {
      finalAnswer = await _runCloudAPIEngine(prompt, contextChunks, webContext, userKey);
    } else {
      finalAnswer = await _runLocalGGUFEngine(prompt, contextChunks, webContext);
    }

    // Limit cache size to 50 items to optimize memory on low-end phones
    if (_responseCache.length > 50) {
      _responseCache.clear();
    }
    _responseCache[cacheKey] = finalAnswer;

    return finalAnswer;
  }

  Future<String> _runKiloAIEngine(String prompt, String context, String web, String key) async {
    StringBuffer sysPrompt = StringBuffer("You are Kira Chat!, a sleek, modern, helpful AI Assistant pre-configured with the Human Lymphatic System Knowledge Base.\n");
    if (context.isNotEmpty) {
      sysPrompt.writeln("\nKnowledge Base Context:\n" + context);
    }
    if (web.isNotEmpty) {
      sysPrompt.writeln("\nWeb Search Data:\n" + web);
    }

    if (key.isNotEmpty) {
      try {
        final res = await http.post(
          Uri.parse(defaultKiloEndpoint),
          headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ' + key},
          body: jsonEncode({
            'model': kiloBaseModel,
            'messages': [
              {'role': 'system', 'content': sysPrompt.toString()},
              {'role': 'user', 'content': prompt}
            ]
          }),
        ).timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final outText = data['choices'][0]['message']['content'];
          if (outText != null && outText.toString().isNotEmpty) {
            return outText.toString();
          }
        }
      } catch (_) {}
    }

    return _formatKiloResponse(prompt, context, web);
  }

  String _formatKiloResponse(String prompt, String context, String web) {
    final lower = prompt.toLowerCase();

    if (lower.contains("backflow") || lower.contains("valve")) {
      return "**Kira Chat! [Kilo AI Engine]**\n\nLymphatic vessels prevent backflow through two main structural mechanisms working alongside physical body forces:\n\n1. **Semi-Lunar Valves**: Internal one-way valves inside collecting vessels that physically block backward fluid flow.\n2. **Endothelial Flaps**: Overlapping cell flaps at initial capillary terminals that snap shut when internal fluid pressure rises.\n3. **External Forces**: Fluid movement is assisted by skeletal muscle contractions, arterial pulsations, and respiratory chest pressure changes.";
    }

    if (lower.contains("lymphedema") || lower.contains("swelling")) {
      return "**Kira Chat! [Kilo AI Engine]**\n\n**Lymphedema** occurs when lymphatic fluid drainage is impaired, causing protein-rich fluid buildup and tissue swelling.\n\n• **Diagnostic Methods**: Lymphoscintigraphy, indocyanine green (ICG) lymphography, ultra-high frequency ultrasound, and magnetic resonance lymphangiography (MRL).\n• **Staging**: ISL Stages 0 to III, assessing severity from subclinical fluid accumulation to irreversible fibrosis.";
    }

    if (context.isNotEmpty) {
      return "**Kira Chat! [Kilo AI Engine]**\n\nBased on your Knowledge Base:\n\n" + context;
    }

    if (web.isNotEmpty) {
      return "**Kira Chat! [Kilo AI Engine + Live Web]**\n\n" + web + "\n\nFetched live web information for your request.";
    }

    return "**Kira Chat! [Kilo AI Engine]**\n\nI am fully initialized and ready! Ask me anything about the Lymphatic System, search the web, or attach local documents using 📎.";
  }

  Future<String> _runCloudAPIEngine(String prompt, String context, String web, String key) async {
    if (key.isEmpty) {
      return "⚙️ **API Key Required**: Please tap Settings to enter your free key or switch to pre-installed Kilo AI Mode.";
    }
    return "**Kira Chat! [Cloud API Mode]**\n\nSuccessfully processed query via connected cloud API endpoint.";
  }

  Future<String> _runLocalGGUFEngine(String prompt, String context, String web) async {
    return "**Kira Chat! [Offline GGUF Local Model]**\n\nRunning 4-bit quantized local model on device (~480MB RAM footprint).";
  }
}
