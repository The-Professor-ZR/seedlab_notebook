import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';

class PhotoStore {
  PhotoStore({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<Directory> _root() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, AppConstants.photosFolder));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<({String id, String path})?> pickAndSave({
    required ImageSource source,
    required String experimentId,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final root = await _root();
    final folder = Directory(p.join(root.path, experimentId));
    if (!await folder.exists()) await folder.create(recursive: true);

    final extension =
    p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
    final saved =
    await File(picked.path).copy(p.join(folder.path, '$id$extension'));
    return (id: id, path: saved.path);
  }

  Future<bool> exists(String path) => File(path).exists();

  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteExperimentFolder(String experimentId) async {
    final root = await _root();
    final folder = Directory(p.join(root.path, experimentId));
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  Future<void> deleteAll() async {
    final root = await _root();
    if (await root.exists()) await root.delete(recursive: true);
  }
}