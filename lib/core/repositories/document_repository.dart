import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class DocumentRepository {
  Future<String> uploadDocument({
    required String vehicleId,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  });
  Future<List<String>> listDocuments(String vehicleId);
  Future<Uint8List> downloadDocument(String path);
  Future<void> deleteDocument(String path);
}

class SupabaseDocumentRepository implements DocumentRepository {
  final SupabaseClient? _customClient;
  static const String _bucketName = 'vehicle-documents';

  SupabaseDocumentRepository({SupabaseClient? client})
      : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  String? get _currentUserId => _client.auth.currentUser?.id;

  @override
  Future<String> uploadDocument({
    required String vehicleId,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final uid = _currentUserId;
    if (uid == null) {
      throw StateError('Cannot upload document: User not signed in.');
    }

    final storagePath = '$uid/$vehicleId/$fileName';
    try {
      await _client.storage.from(_bucketName).uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(
              contentType: contentType ?? 'application/pdf',
              upsert: true,
            ),
          );
      return storagePath;
    } catch (e) {
      debugPrint('SupabaseDocumentRepository uploadDocument error: $e');
      rethrow;
    }
  }

  @override
  Future<List<String>> listDocuments(String vehicleId) async {
    final uid = _currentUserId;
    if (uid == null) return [];

    try {
      final objects = await _client.storage.from(_bucketName).list(path: '$uid/$vehicleId');
      return objects.map((obj) => '$uid/$vehicleId/${obj.name}').toList();
    } catch (e) {
      debugPrint('SupabaseDocumentRepository listDocuments error: $e');
      return [];
    }
  }

  @override
  Future<Uint8List> downloadDocument(String path) async {
    try {
      return await _client.storage.from(_bucketName).download(path);
    } catch (e) {
      debugPrint('SupabaseDocumentRepository downloadDocument error: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteDocument(String path) async {
    try {
      await _client.storage.from(_bucketName).remove([path]);
    } catch (e) {
      debugPrint('SupabaseDocumentRepository deleteDocument error: $e');
      rethrow;
    }
  }
}
