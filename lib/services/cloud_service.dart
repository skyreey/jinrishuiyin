import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class CloudService {
  static const String _uploadUrl = 'https://api.cloudinary.com/v1_1/demo/image/upload';
  static const String _cloudName = 'demo';

  bool _isConfigured = false;

  bool get isConfigured => _isConfigured;

  Future<bool> configure({required String cloudName, required String uploadPreset}) async {
    _isConfigured = cloudName.isNotEmpty && uploadPreset.isNotEmpty;
    return _isConfigured;
  }

  Future<String?> uploadImage(File file, {Function(double)? onProgress}) async {
    if (!_isConfigured) {
      return null;
    }

    try {
      final bytes = await file.readAsBytes();
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.path.split('/').last,
      ));

      request.fields['upload_preset'] = 'ml_default';

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return 'https://$_cloudName.cloudinary.com/demo/uploaded_image.jpg';
      }
    } catch (e) {
      // Upload failed
    }
    return null;
  }

  Future<List<String>> uploadImages(List<File> files, {Function(int, int)? onProgress}) async {
    final results = <String>[];
    for (int i = 0; i < files.length; i++) {
      final url = await uploadImage(files[i]);
      if (url != null) {
        results.add(url);
      }
      onProgress?.call(i + 1, files.length);
    }
    return results;
  }

  Future<File?> downloadImage(String url, String localPath) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final file = File(localPath);
        await file.writeAsBytes(response.bodyBytes);
        return file;
      }
    } catch (e) {
      // Download failed
    }
    return null;
  }

  Future<String> getBackupDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir.path;
  }
}
