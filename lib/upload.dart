import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data.dart';

const genreList = [
  'Action', 'Adventure', 'Animation', 'Biography', 'Comedy', 'Crime',
  'Documentary', 'Drama', 'Family', 'Fantasy', 'History', 'Horror', 'Music',
  'Musical', 'Mystery', 'Romance', 'Sci-Fi', 'Sport', 'Supernatural',
  'Thriller', 'War', 'Western'
];

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _UploadState();
}

class _UploadState extends State<UploadScreen> {
  final c = <String, TextEditingController>{};
  TextEditingController field(String k) =>
      c.putIfAbsent(k, TextEditingController.new);
  String v(String k) => field(k).text.trim();

  String type = 'movie';
  final genres = <String>{};
  XFile? picture;
  String? id, message;
  bool busy = false;
  final saved = <String>[];

  Widget input(String key, String label, {bool number = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
          controller: field(key),
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder())));

  Future<void> saveTitle() async {
    final year = int.tryParse(v('year'));
    if (v('title').isEmpty || year == null || genres.isEmpty) {
      throw 'Enter a title, release year and 1 to 3 genres';
    }
    if (picture == null) throw 'Choose a thumbnail';
    final bytes = await picture!.readAsBytes();
    if (bytes.length > 512000) throw 'The thumbnail is over 500 KB';
    final row = {
      'type': type,
      'title': v('title'),
      'release_year': year,
      'genres': genres.toList(),
      'description': v('description'),
      'keywords': v('keywords'),
    };
    id ??= (await db.from('titles').insert(row).select('id').single())['id'];
    final png = picture!.name.toLowerCase().endsWith('.png');
    final path = '$id.${png ? 'png' : 'jpg'}';
    await db.storage.from('thumbnails').uploadBinary(path, bytes,
        fileOptions: FileOptions(
            upsert: true, contentType: png ? 'image/png' : 'image/jpeg'));
    await db.from('titles').update({...row, 'thumbnail_path': path}).eq('id', id!);
  }

  Future<void> checkLinks(Map<String, String> target) async {
    if (v('240p').isEmpty) throw 'The 240p link is required';
    for (final q in ['240p', '480p', '720p']) {
      if (v(q).isEmpty) continue;
      setState(() => message = 'Checking $q…');
      final r = await db.functions.invoke('check-video-link',
          body: {'url': v(q), 'quality': q, ...target});
      if (r.data['approved'] != true) {
        throw '$q rejected: ${r.data['message']}. ${r.data['advice'] ?? ''}';
      }
    }
  }

  Future<void> saveEpisode() async {
    final s = int.tryParse(v('season')), e = int.tryParse(v('episode'));
    if (s == null || e == null) throw 'Enter season and episode numbers';
    final season = await db
        .from('seasons')
        .upsert({'title_id': id, 'season_number': s},
            onConflict: 'title_id,season_number')
        .select('id')
        .single();
    final ep = await db
        .from('episodes')
        .upsert({
          'season_id': season['id'],
          'episode_number': e,
          'title': v('episodeTitle').isEmpty ? null : v('episodeTitle'),
        }, onConflict: 'season_id,episode_number')
        .select('id')
        .single();
    await checkLinks({'episode_id': ep['id']});
    await db.from('episodes').update({'status': 'published'}).eq('id', ep['id']);
    saved.add('Season $s, episode $e');
    for (final k in ['episodeTitle', '240p', '480p', '720p']) {
      field(k).clear();
    }
    field('episode').text = '${e + 1}';
  }

  Future<void> run(Future<void> Function() job) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await job();
    } catch (e) {
      message = e is PostgrestException ? e.message : '$e';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> publish() async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('Review'),
              content: Text(
                  '${v('title')} (${v('year')})\n${genres.join(', ')}\n${saved.join('\n')}'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(d, false),
                    child: const Text('Edit')),
                FilledButton(
                    onPressed: () => Navigator.pop(d, true),
                    child: const Text('Publish')),
              ],
            ));
    if (ok != true) return;
    await run(() async {
      await saveTitle();
      if (type == 'movie') await checkLinks({'title_id': id!});
      await db.from('titles').update({'status': 'published'}).eq('id', id!);
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  void initState() {
    super.initState();
    field('season').text = '1';
    field('episode').text = '1';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Upload')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'movie', label: Text('Movie')),
                    ButtonSegment(value: 'series', label: Text('Series')),
                  ],
                  selected: {type},
                  onSelectionChanged: id == null
                      ? (s) => setState(() => type = s.first)
                      : null),
              const SizedBox(height: 12),
              input('title', 'Title'),
              input('keywords', 'Other names or spellings people may search'),
              input('year', 'Release year', number: true),
              input('description', 'Description'),
              Wrap(spacing: 6, children: [
                for (final g in genreList)
                  FilterChip(
                      label: Text(g),
                      selected: genres.contains(g),
                      onSelected: (on) => setState(() {
                            if (!on) {
                              genres.remove(g);
                            } else if (genres.length < 3) {
                              genres.add(g);
                            }
                          }))
              ]),
              OutlinedButton.icon(
                  icon: const Icon(Icons.image),
                  label: Text(picture?.name ?? 'Choose thumbnail'),
                  onPressed: () async {
                    final p = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 720,
                        imageQuality: 80);
                    if (p != null) setState(() => picture = p);
                  }),
              const SizedBox(height: 12),
              if (type == 'series') ...[
                input('season', 'Season', number: true),
                input('episode', 'Episode', number: true),
                input('episodeTitle', 'Episode title (optional)'),
              ],
              input('240p', '240p link (required)'),
              input('480p', '480p link (optional)'),
              input('720p', '720p link (optional)'),
              for (final s in saved) Text('✓ $s'),
              if (message != null)
                Text(message!, style: const TextStyle(color: Colors.orange)),
              if (busy) const LinearProgressIndicator(),
              if (type == 'series')
                OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => run(() async {
                              await saveTitle();
                              await saveEpisode();
                            }),
                    child: const Text('Save episode')),
              FilledButton(
                  onPressed: busy || (type == 'series' && saved.isEmpty)
                      ? null
                      : publish,
                  child: const Text('Review and publish')),
            ]),
          ),
        ),
      );
}
