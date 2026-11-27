import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ai_engine_service.dart';

class SettingsDialog extends StatefulWidget {
  final AIMode currentMode;
  final bool enableWebAccess;
  final Function(AIMode, bool) onSettingsSaved;

  const SettingsDialog({
    super.key,
    required this.currentMode,
    required this.enableWebAccess,
    required this.onSettingsSaved,
  });

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late AIMode _selectedMode;
  late bool _webAccess;
  final _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.currentMode;
    _webAccess = widget.enableWebAccess;
    _loadKey();
  }

  Future<void> _loadKey() async {
    final prefs = await SharedPreferences.getInstance();
    _keyController.text = prefs.getString('user_api_key') ?? '';
  }

  Future<void> _saveKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_api_key', _keyController.text.trim());
    await prefs.setInt('ai_mode_index', _selectedMode.index);
    await prefs.setBool('enable_web_access', _webAccess);

    widget.onSettingsSaved(_selectedMode, _webAccess);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E2C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.tune, color: Color(0xFF6C5CE7)),
          SizedBox(width: 10),
          Text("Kira Chat! Settings", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("AI Engine Mode", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            RadioListTile<AIMode>(
              activeColor: const Color(0xFF6C5CE7),
              title: const Text("Kilo AI Base Engine (Pre-installed)", style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: const Text("Zero-setup installation model", style: TextStyle(color: Colors.white38, fontSize: 11)),
              value: AIMode.kiloAI,
              groupValue: _selectedMode,
              onChanged: (val) => setState(() => _selectedMode = val!),
            ),
            RadioListTile<AIMode>(
              activeColor: const Color(0xFF6C5CE7),
              title: const Text("Free Cloud API Key Mode", style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: const Text("Zero local RAM usage (~120MB footprint)", style: TextStyle(color: Colors.white38, fontSize: 11)),
              value: AIMode.cloudAPI,
              groupValue: _selectedMode,
              onChanged: (val) => setState(() => _selectedMode = val!),
            ),
            RadioListTile<AIMode>(
              activeColor: const Color(0xFF6C5CE7),
              title: const Text("Offline GGUF Local Model", style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: const Text("4-bit quantization for 2GB RAM phones", style: TextStyle(color: Colors.white38, fontSize: 11)),
              value: AIMode.localGGUF,
              groupValue: _selectedMode,
              onChanged: (val) => setState(() => _selectedMode = val!),
            ),
            const Divider(color: Colors.white12),
            SwitchListTile(
              activeColor: const Color(0xFF00B894),
              title: const Text("Live Internet Access (google.com)", style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: const Text("Allows fetching web search data", style: TextStyle(color: Colors.white38, fontSize: 11)),
              value: _webAccess,
              onChanged: (val) => setState(() => _webAccess = val),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keyController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Free API Key (Optional)",
                labelStyle: const TextStyle(color: Colors.white54),
                hintText: "Enter your key...",
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: const Color(0xFF2D2D44),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.white54))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C5CE7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _saveKey,
          child: const Text("Save & Apply", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
