import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/characters/presentation/cubit/character_cubit.dart';
import 'features/characters/presentation/pages/character_list_page.dart';
import 'patterns/mvc/mvc_page.dart';
import 'patterns/mvp/mvp_page.dart';
import 'patterns/mvvm/mvvm_page.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize all dependencies
  await di.init();

  runApp(const StarWarsApp());
}

class StarWarsApp extends StatelessWidget {
  const StarWarsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Star Wars Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.blue.shade800,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final _characterCubit = di.sl<CharacterCubit>()..fetchCharacters();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Star Wars - Examples')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Characters (existing)'),
            subtitle: const Text('Open the original character list page'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: _characterCubit,
                child: const CharacterListPage(),
              ),
            )),
          ),
          const Divider(),
          ListTile(
            title: const Text('MVC Example'),
            subtitle: const Text('Simple counter using MVC pattern'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const MVCPage(),
            )),
          ),
          ListTile(
            title: const Text('MVP Example'),
            subtitle: const Text('Simple counter using MVP pattern'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const MVPPage(),
            )),
          ),
          ListTile(
            title: const Text('MVVM Example'),
            subtitle: const Text('Simple counter using MVVM pattern'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const MVVMPage(),
            )),
          ),
        ],
      ),
    );
  }
}
