import 'package:file_picker/file_picker.dart';

class FilePickerService {
  static Future<PlatformFile?> pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt', 'md', 'json', 'csv'],
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        return result.files.first;
      }
    } catch (_) {}
    return null;
  }
}
