import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data.dart';
import 'screens.dart';

const amber = Color(0xFFFFB347);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  if (view.physicalSize.shortestSide / view.devicePixelRatio < 600) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  runApp(MaterialApp(
    title: 'ENTUR',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(primary: amber, surface: Colors.black),
      scaffoldBackgroundColor: Colors.black,
      navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.black, indicatorColor: Color(0x33FFB347)),
      navigationRailTheme: const NavigationRailThemeData(
          backgroundColor: Colors.black, indicatorColor: Color(0x33FFB347)),
    ),
    home: const Shell(),
  ));
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  static const items = [
    (Icons.home_filled, 'Home'),
    (Icons.explore, 'Explore'),
    (Icons.video_library, 'Library'),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.width > size.height && size.width >= 900;
    final body = SafeArea(
      child: IndexedStack(
          index: tab,
          children: const [HomeScreen(), ExploreScreen(), LibraryScreen()]),
    );
    void go(int i) => setState(() => tab = i);
    return Scaffold(
      body: side
          ? Row(children: [
              NavigationRail(
                selectedIndex: tab,
                onDestinationSelected: go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final i in items)
                    NavigationRailDestination(
                        icon: Icon(i.$1), label: Text(i.$2))
                ],
              ),
              Expanded(child: body),
            ])
          : body,
      bottomNavigationBar: side
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: go,
              destinations: [
                for (final i in items)
                  NavigationDestination(icon: Icon(i.$1), label: i.$2)
              ],
            ),
    );
  }
}
