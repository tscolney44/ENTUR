import 'package:flutter/material.dart';
import 'data.dart';
import 'player.dart';

class Poster extends StatelessWidget {
  const Poster(this.t, {super.key});
  final DbRow t;
  @override
  Widget build(BuildContext context) {
    final url = thumb(t);
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => DetailsScreen(t))),
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: url == null
              ? Center(child: Text(t['title']))
              : Image.network(url, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

class TitlesBuilder extends StatefulWidget {
  const TitlesBuilder(this.builder, {super.key});
  final Widget Function(List<DbRow>) builder;
  @override
  State<TitlesBuilder> createState() => _TitlesState();
}

class _TitlesState extends State<TitlesBuilder> {
  late Future<List<DbRow>> data = fetchTitles();
  Future<void> reload() async {
    setState(() {
      data = fetchTitles();
    });
    await data;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<DbRow>>(
        future: data,
        builder: (_, s) {
          if (s.hasError) {
            return Center(
                child: FilledButton(
                    onPressed: reload, child: const Text('Retry')));
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
              onRefresh: reload, child: widget.builder(s.data!));
        },
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  Widget row(String name, List<DbRow> list) => list.isEmpty
      ? const SizedBox()
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.all(12),
              child: Text(name, style: const TextStyle(fontSize: 18))),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Poster(list[i]),
            ),
          ),
        ]);

  @override
  Widget build(BuildContext context) => TitlesBuilder((all) {
        if (all.isEmpty) {
          return ListView(children: const [
            SizedBox(height: 200),
            Center(child: Text('Nothing here yet'))
          ]);
        }
        final hero =
            all.firstWhere((t) => t['is_featured'] == true, orElse: () => all[0]);
        final genres = {for (final t in all) ...List<String>.from(t['genres'])};
        return ListView(children: [
          Center(child: SizedBox(height: 360, child: Poster(hero))),
          const SizedBox(height: 8),
          Center(
              child: Text(hero['title'],
                  style: Theme.of(context).textTheme.headlineSmall)),
          Center(
            child: FilledButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => DetailsScreen(hero))),
              child: const Text('Details'),
            ),
          ),
          row('New Releases', all.take(15).toList()),
          row('Movies', all.where((t) => t['type'] == 'movie').toList()),
          row('Series', all.where((t) => t['type'] == 'series').toList()),
          for (final g in genres)
            row(g, all.where((t) => t['genres'].contains(g)).toList()),
        ]);
      });
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});
  @override
  Widget build(BuildContext context) => TitlesBuilder((all) => GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 160,
            childAspectRatio: 2 / 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8),
        itemCount: all.length,
        itemBuilder: (_, i) => Poster(all[i]),
      ));
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: db.auth.onAuthStateChange,
        builder: (_, __) {
          final user = db.auth.currentUser;
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(user?.email ?? 'Nothing here yet'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => user == null ? signIn() : db.auth.signOut(),
                child: Text(user == null ? 'Sign in with Google' : 'Sign out'),
              ),
            ]),
          );
        },
      );
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.t, {super.key});
  final DbRow t;

  void watch(BuildContext context, {String? episodeId}) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => PlayerScreen(t['id'], episodeId: episodeId)));

  @override
  Widget build(BuildContext context) {
    final url = thumb(t);
    return Scaffold(
      appBar: AppBar(title: Text(t['title'])),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (url != null) Image.network(url, height: 300),
        const SizedBox(height: 12),
        Text('${t['release_year']} · ${(t['genres'] as List).join(', ')}'),
        const SizedBox(height: 8),
        Text(t['description'] ?? ''),
        const SizedBox(height: 12),
        if (t['type'] == 'movie')
          FilledButton.icon(
              onPressed: () => watch(context),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Watch'))
        else
          FutureBuilder<List<DbRow>>(
            future: fetchSeasons(t['id']),
            builder: (_, s) {
              if (s.hasError) return const Text('Could not load episodes');
              if (!s.hasData) return const LinearProgressIndicator();
              return Column(children: [
                for (final season in s.data!)
                  ExpansionTile(
                    initiallyExpanded: season['season_number'] == 1,
                    title: Text('Season ${season['season_number']}'),
                    children: [
                      for (final e in List<DbRow>.from(season['episodes'])
                        ..sort((a, b) => (a['episode_number'] as int)
                            .compareTo(b['episode_number'] as int)))
                        if (e['status'] == 'published')
                          ListTile(
                            leading: Text('${e['episode_number']}'),
                            title: Text(e['title'] ??
                                'Episode ${e['episode_number']}'),
                            trailing: const Icon(Icons.play_arrow),
                            onTap: () => watch(context, episodeId: e['id']),
                          ),
                    ],
                  ),
              ]);
            },
          ),
      ]),
    );
  }
}
