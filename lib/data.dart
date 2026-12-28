import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://nlmkpodsybkkqjqllley.supabase.co';
const supabaseKey = 'sb_publishable_OOxAhqSC3Q0tokB4R2Rx8A_UxXvTeee';
SupabaseClient get db => Supabase.instance.client;

typedef DbRow = Map<String, dynamic>;

Future<List<DbRow>> fetchTitles() => db
    .from('titles')
    .select()
    .eq('status', 'published')
    .order('published_at', ascending: false)
    .limit(100);

Future<List<DbRow>> fetchSeasons(String titleId) => db
    .from('seasons')
    .select('season_number, episodes(id, episode_number, title, status)')
    .eq('title_id', titleId)
    .order('season_number');

String? thumb(DbRow t) => t['thumbnail_path'] == null
    ? null
    : db.storage.from('thumbnails').getPublicUrl(t['thumbnail_path']);

Future<String> videoUrl({String? titleId, String? episodeId}) async {
  final r = await db.functions.invoke('get-video-url', body: {
    if (titleId != null) 'title_id': titleId,
    if (episodeId != null) 'episode_id': episodeId,
  });
  return r.data['url'] as String;
}

Future<void> saveProgress(
    String titleId, String? episodeId, int position, int duration) async {
  final user = db.auth.currentUser;
  if (user == null) return;
  await db.from('watch_progress').upsert({
    'user_id': user.id,
    'title_id': titleId,
    'episode_id': episodeId,
    'position_seconds': position,
    'duration_seconds': duration,
    'completed': duration > 0 && position >= duration * 0.95,
  }, onConflict: 'user_id,title_id,episode_id');
}

Future<void> signIn() => db.auth.signInWithOAuth(OAuthProvider.google,
    redirectTo: kIsWeb ? Uri.base.origin : 'entur://login-callback');
