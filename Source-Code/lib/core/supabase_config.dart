/// Supabase client configuration for AntenatalVault.
/// Only the public URL and publishable key are stored here — never a secret or service_role key.
abstract final class SupabaseConfig {
  static const String url = 'https://tyfemhnhvsvfjoeyaowh.supabase.co';
  static const String publishableKey =
      'sb_publishable_DVVu__UCpsiQwTsqSSXnnA_iNRGwqdY';

  static bool isInitialized = false;
}
