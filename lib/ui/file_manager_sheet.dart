import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/file_picker_service.dart';

class FileManagerSheet extends StatefulWidget {
  final Function(String title, String content) onFileImported;
  final Function(String title) onFileRemoved;
  final int totalIndexedChunks;
  final List<String> loadedFiles;

  const FileManagerSheet({
    super.key,
    required this.onFileImported,
    required this.onFileRemoved,
    required this.totalIndexedChunks,
    required this.loadedFiles,
  });

  @override
  State<FileManagerSheet> createState() => _FileManagerSheetState();
}

class _FileManagerSheetState extends State<FileManagerSheet> {
  bool _isImporting = false;
  String? _statusMessage;

  Future<void> _handleFilePick() async {
    setState(() => _isImporting = true);
    final file = await FilePickerService.pickDocument();

    if (file != null) {
      String content = "";
      if (file.bytes != null) {
        content = utf8.decode(file.bytes!, allowMalformed: true);
      } else {
        content = "Sample content from " + file.name;
      }

      widget.onFileImported(file.name, content);
      setState(() {
        _isImporting = false;
        _statusMessage = "Successfully added '" + file.name + "' to Knowledge Base!";
      });
    } else {
      setState(() => _isImporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E2C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.folder_special, color: Color(0xFF00B894)),
                  SizedBox(width: 10),
                  Text("Add Knowledge Files", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 8),
          Text("Indexing " + widget.totalIndexedChunks.toString() + " chunks across " + widget.loadedFiles.length.toString() + " files.", style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00B894),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: _isImporting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.attach_file, color: Colors.white),
            label: Text(_isImporting ? "Processing Document..." : "Select Document (.pdf, .txt, .md, .json)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onPressed: _isImporting ? null : _handleFilePick,
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF00B894).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF00B894), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_statusMessage!, style: const TextStyle(color: Color(0xFF00B894), fontSize: 12))),
                ],
              ),
            )
          ],
          const SizedBox(height: 16),
          const Text("Loaded Sources:", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.loadedFiles.length,
              itemBuilder: (context, index) {
                final file = widget.loadedFiles[index];
                final isBundled = file.contains("encyclopedia");
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFF2D2D44), borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    children: [
                      Icon(isBundled ? Icons.auto_stories : Icons.description, color: isBundled ? const Color(0xFF6C5CE7) : const Color(0xFF00B894), size: 18),
                      const SizedBox(width: 10),
                      Expanded(child: Text(file.split('/').last, style: const TextStyle(color: Colors.white, fontSize: 12), overflow: TextOverflow.ellipsis)),
                      if (!isBundled)
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                          onPressed: () {
                            widget.onFileRemoved(file);
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
