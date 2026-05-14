import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class SupabaseImageService {
  SupabaseImageService._();

  static final SupabaseImageService instance = SupabaseImageService._();

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Supabase is not configured. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = 'products/$fileName';
    try {
      // Upload bytes (uploadBinary available in supabase-flutter)
      await _client.storage.from(SupabaseConfig.bucket).uploadBinary(path, bytes);
    } catch (e) {
      // Rethrow as StateError for the caller to handle
      throw StateError('Supabase upload failed: $e');
    }

    final url = _client.storage.from(SupabaseConfig.bucket).getPublicUrl(path);
    return url;
  }
}
