import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../database/app_database.dart';
import '../../services/profile_service.dart';

/// Backup v2: a zip containing `data.json` plus every document image and the
/// profile photo, so a restore brings back the practice — not just the rows.
/// v1 plain-JSON backups still import for backwards compatibility.
class BackupRestoreService {
  BackupRestoreService(this._db);
  final AppDatabase _db;

  Future<String> _buildBackupJson() async {
    final courts = await _db.select(_db.courts).get();
    final cases = await _db.select(_db.cases).get();
    final hearings = await _db.select(_db.hearings).get();
    final folders = await _db.select(_db.documentFolders).get();
    final images = await _db.select(_db.documentImages).get();

    final data = {
      'version': 2,
      'courts': courts.map((e) => e.toJson()).toList(),
      'cases': cases.map((e) => e.toJson()).toList(),
      'hearings': hearings.map((e) => e.toJson()).toList(),
      'documentFolders': folders.map((e) => e.toJson()).toList(),
      'documentImages': images.map((e) => e.toJson()).toList(),
    };

    return jsonEncode(data);
  }

  /// Zip with data.json + documents/ + profile photo. Document entries are
  /// named `documents/img_<id><ext>` so import can rewrite each row's path.
  Future<Uint8List> _buildBackupZip() async {
    final archive = Archive();
    archive.addFile(ArchiveFile.string('data.json', await _buildBackupJson()));

    final images = await _db.select(_db.documentImages).get();
    for (final img in images) {
      try {
        final f = File(img.filePath);
        if (await f.exists()) {
          final ext = p.extension(img.filePath);
          archive.addFile(
            ArchiveFile.bytes(
              'documents/img_${img.id}$ext',
              await f.readAsBytes(),
            ),
          );
        }
      } catch (_) {
        // A missing file shouldn't sink the whole backup.
      }
    }

    try {
      final profile = await ProfileService.instance.getProfile();
      if (profile.photoPath != null) {
        final photo = File(profile.photoPath!);
        if (await photo.exists()) {
          final ext = p.extension(profile.photoPath!);
          archive.addFile(
            ArchiveFile.bytes('profile/photo$ext', await photo.readAsBytes()),
          );
        }
      }
    } catch (_) {}

    return ZipEncoder().encodeBytes(archive);
  }

  Future<String?> exportBackup() async {
    try {
      if (kIsWeb) {
        return null; // Web relies on shareBackup.
      }

      final bytes = await _buildBackupZip();
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Backup',
        fileName:
            'advocato_backup_${DateTime.now().millisecondsSinceEpoch}.zip',
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );

      if (path != null) {
        await File(path).writeAsBytes(bytes);
        return path;
      }
    } catch (e) {
      debugPrint('Export error: $e');
    }
    return null;
  }

  Future<bool> shareBackup() async {
    try {
      if (kIsWeb) {
        // Web has no document files to bundle; share the JSON snapshot.
        final jsonStr = await _buildBackupJson();
        await Share.share(jsonStr, subject: 'Advocato Backup.json');
      } else {
        final bytes = await _buildBackupZip();
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/advocato_backup.zip');
        await tempFile.writeAsBytes(bytes);
        await Share.shareXFiles([
          XFile(tempFile.path),
        ], subject: 'Advocato Backup');
      }
      return true;
    } catch (e) {
      debugPrint('Share error: $e');
      return false;
    }
  }

  Future<bool> importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip', 'json'],
        withData: kIsWeb,
      );

      if (result == null) return false;

      final file = result.files.single;
      final isZip = (file.extension ?? '').toLowerCase() == 'zip';

      if (isZip && !kIsWeb) {
        final bytes = file.bytes ?? await File(file.path!).readAsBytes();
        return _importZip(bytes);
      }

      // Legacy v1 JSON backup.
      String jsonStr;
      if (kIsWeb) {
        jsonStr = utf8.decode(file.bytes!);
      } else {
        jsonStr = await File(file.path!).readAsString();
      }
      await _restoreRows(jsonDecode(jsonStr) as Map<String, dynamic>);
      return true;
    } catch (e) {
      debugPrint('Import error: $e');
    }
    return false;
  }

  Future<bool> _importZip(Uint8List bytes) async {
    final archive = ZipDecoder().decodeBytes(bytes);

    final dataEntry = archive.findFile('data.json');
    if (dataEntry == null) {
      debugPrint('Import error: data.json missing from backup zip');
      return false;
    }
    final data =
        jsonDecode(utf8.decode(dataEntry.content as List<int>))
            as Map<String, dynamic>;
    await _restoreRows(data);

    // Extract document files and point each row at its restored copy.
    final docsDir = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'advocato_docs'),
    );
    await docsDir.create(recursive: true);

    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      if (entry.name.startsWith('documents/img_')) {
        final base = p.basename(entry.name); // img_<id><ext>
        final idPart = base.substring(
          4,
          base.length - p.extension(base).length,
        );
        final imageId = int.tryParse(idPart);
        if (imageId == null) continue;
        final outPath = p.join(docsDir.path, base);
        await File(outPath).writeAsBytes(entry.content as List<int>);
        await (_db.update(_db.documentImages)
              ..where((t) => t.id.equals(imageId)))
            .write(DocumentImagesCompanion(filePath: Value(outPath)));
      } else if (entry.name.startsWith('profile/photo')) {
        final outPath = p.join(
          docsDir.path,
          'profile_photo${p.extension(entry.name)}',
        );
        await File(outPath).writeAsBytes(entry.content as List<int>);
        final profile = await ProfileService.instance.getProfile();
        await ProfileService.instance.saveProfile(
          profile.copyWith(photoPath: outPath),
        );
      }
    }
    return true;
  }

  Future<void> _restoreRows(Map<String, dynamic> data) async {
    await _db.transaction(() async {
      // Replaces rows with matching IDs, inserts the rest.
      if (data['courts'] != null) {
        for (var c in data['courts']) {
          await _db
              .into(_db.courts)
              .insert(
                Court.fromJson(c).toCompanion(true),
                mode: InsertMode.replace,
              );
        }
      }
      if (data['cases'] != null) {
        for (var c in data['cases']) {
          await _db
              .into(_db.cases)
              .insert(
                Case.fromJson(c).toCompanion(true),
                mode: InsertMode.replace,
              );
        }
      }
      if (data['hearings'] != null) {
        for (var h in data['hearings']) {
          await _db
              .into(_db.hearings)
              .insert(
                Hearing.fromJson(h).toCompanion(true),
                mode: InsertMode.replace,
              );
        }
      }
      if (data['documentFolders'] != null) {
        for (var f in data['documentFolders']) {
          await _db
              .into(_db.documentFolders)
              .insert(
                DocumentFolder.fromJson(f).toCompanion(true),
                mode: InsertMode.replace,
              );
        }
      }
      if (data['documentImages'] != null) {
        for (var i in data['documentImages']) {
          await _db
              .into(_db.documentImages)
              .insert(
                DocumentImage.fromJson(i).toCompanion(true),
                mode: InsertMode.replace,
              );
        }
      }
    });
  }
}

final backupRestoreServiceProvider = Provider(
  (ref) => BackupRestoreService(AppDatabase.instance),
);
