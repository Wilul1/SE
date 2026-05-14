class SupabaseConfig {
  // Supabase project settings — set from dashboard
  static const String url = 'https://wpnvpvfbndujuymajvtz.supabase.co';
  static const String anonKey = 'sb_publishable_gmtkt6r-Z5m5o6o7sM3-RQ_VehDT9GP';
  static const String bucket = 'product-images';

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty && bucket.isNotEmpty;
}
