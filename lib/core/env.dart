/// Supabase project settings.
/// Run with:
/// flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=xxxx
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL',
      defaultValue: 'https://jiibcjvytddxtnivuvmj.supabase.co');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY',
      defaultValue:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImppaWJjanZ5dGRkeHRuaXZ1dm1qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTcwOTAxNjMsImV4cCI6MjExMjY2NjE2M30.LSxw0SPlOPo5lTm7S9XE3VTAeTdF5WY4mBEKrmSkHDI');
}
