import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data.dart';
import 'main.dart';
import 'upload.dart';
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  String filter = 'All';

  Widget row(String name, List<DbRow> list) => list.isEmpty
      ? const SizedBox()
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              margin: const EdgeInsets.fromLTRB(12, 18, 12, 10),
              padding: const EdgeInsets.only(left: 8),
              decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: amber, width: 4))),
              child: Text(name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold))),
          SizedBox(
              height: MediaQuery.sizeOf(context).width < 600 ? 170 : 230,
              child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => Poster(list[i]))),
        ]);

  void open(DbRow t) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => DetailsScreen(t)));

  Widget hero(DbRow t) {
    final url = thumb(t);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.56,
      child: Stack(fit: StackFit.expand, children: [
        if (url != null)
          Image.network(url,
              fit: BoxFit.cover, alignment: Alignment.topCenter),
        const DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black54, Colors.transparent, Colors.black],
                    stops: [0, .45, 1]))),
        Positioned(
          left: 16,
          right: 16,
          bottom: 8,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t['title'],
                style:
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
            Text((t['genres'] as List).join(' · ')),
            const SizedBox(height: 10),
            Wrap(spacing: 10, children: [
              FilledButton.icon(
                  autofocus: true,
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black),
                  onPressed: () => t['type'] == 'movie'
                      ? Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PlayerScreen(t['id'])))
                      : open(t),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Watch')),
              FilledButton.tonalIcon(
                  onPressed: () => open(t),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Details')),
            ]),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        TitlesBuilder((all) {
          final list = all
              .where((t) =>
                  filter == 'All' ||
                  (filter == 'Movies' && t['type'] == 'movie') ||
                  (filter == 'Series' && t['type'] == 'series') ||
                  t['genres'].contains(filter))
              .toList();
          final genres = {for (final t in all) ...List<String>.from(t['genres'])};
          return ListView(padding: EdgeInsets.zero, children: [
            if (list.isEmpty)
              const SizedBox(
                  height: 320, child: Center(child: Text('Nothing here yet')))
            else
              hero(list.firstWhere((t) => t['is_featured'] == true,
                  orElse: () => list.first)),
            SizedBox(
              height: 52,
              child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final f in ['All', 'Movies', 'Series', ...genres])
                      Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                              label: Text(f),
                              selected: filter == f,
                              onSelected: (_) => setState(() => filter = f)))
                  ]),
            ),
            row('New Releases', list.take(15).toList()),
            row('Movies', list.where((t) => t['type'] == 'movie').toList()),
            row('Series', list.where((t) => t['type'] == 'series').toList()),
            for (final g in genres)
              row(g, list.where((t) => t['genres'].contains(g)).toList()),
          ]);
        }),
        Positioned(
            top: 8, left: 14, child: Image.asset('assets/logo.png', height: 44)),
        Positioned(
            top: 6,
            right: 8,
            child: IconButton(
                icon: const Icon(Icons.search, size: 28),
                onPressed: () =>
                    showSearch(context: context, delegate: Search()))),
      ]);
}

class Search extends SearchDelegate<void> {
  @override
  ThemeData appBarTheme(BuildContext context) => Theme.of(context);
  @override
  List<Widget> buildActions(BuildContext context) =>
      [IconButton(icon: const Icon(Icons.close), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext context) =>
      BackButton(onPressed: () => close(context, null));
  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);
  @override
  Widget buildSuggestions(BuildContext context) => query.trim().length < 2
      ? const SizedBox()
      : FutureBuilder(
          future: db.rpc('search_titles', params: {'q': query}),
          builder: (_, s) {
            if (s.hasError) return const Center(child: Text('Search failed'));
            if (s.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            final found = List<DbRow>.from(s.data as List);
            if (found.isEmpty) {
              return const Center(child: Text('No close matches'));
            }
            return GridView.extent(
                maxCrossAxisExtent: 160,
                childAspectRatio: 2 / 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                padding: const EdgeInsets.all(12),
                children: [for (final t in found) Poster(t)]);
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

  Widget link(String name, String url) => ListTile(
      title: Text(name),
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication));

  void settings(BuildContext context) => showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const ListTile(title: Text('ENTUR 0.2.0')),
              link('Check for updates',
                  'https://github.com/tscolney44/ENTUR/releases'),
              link('News and contact', 'https://tscolney.blogspot.com'),
              link('Privacy policy', 'https://entur.pages.dev/privacy.html'),
            ]),
          ));

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: db.auth.onAuthStateChange,
        builder: (_, __) {
          final user = db.auth.currentUser;
          return Stack(children: [
            Positioned(
                top: 6,
                right: 8,
                child: IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () => settings(context))),
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Image.asset('assets/logo.png', height: 96),
                const SizedBox(height: 16),
                if (user != null) Text(user.email ?? ''),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => user == null ? signIn() : db.auth.signOut(),
                  child:
                      Text(user == null ? 'Sign in with Google' : 'Sign out'),
                ),
                if (user != null)
                  FutureBuilder(
                    future: db
                        .from('profiles')
                        .select('role')
                        .eq('id', user.id)
                        .single(),
                    builder: (_, s) => s.data?['role'] != 'developer'
                        ? const SizedBox()
                        : OutlinedButton.icon(
                            icon: const Icon(Icons.upload),
                            label: const Text('Upload movie or series'),
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const UploadScreen()))),
                  ),
              ]),
            ),
          ]);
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
