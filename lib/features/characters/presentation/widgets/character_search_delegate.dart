import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/character.dart';
import '../cubit/character_cubit.dart';
import '../cubit/character_state.dart';

/// Custom search delegate for searching Star Wars characters.
class CharacterSearchDelegate extends SearchDelegate<Character?> {
  final CharacterCubit cubit;

  CharacterSearchDelegate({required this.cubit});

  @override
  String get searchFieldLabel => 'Search characters...';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.trim().isEmpty) {
      return const Center(child: Text('Type a name to search'));
    }

    cubit.search(query);

    return BlocBuilder<CharacterCubit, CharacterState>(
      bloc: cubit,
      builder: (context, state) {
        if (state is CharacterLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is CharacterSearchLoaded) {
          if (state.results.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('No characters found for "$query"'),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: state.results.length,
            itemBuilder: (context, index) {
              final character = state.results[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(character.name[0]),
                ),
                title: Text(character.name),
                subtitle: Text('${character.gender} • ${character.birthYear}'),
                onTap: () => close(context, character),
              );
            },
          );
        }

        if (state is CharacterError) {
          return Center(child: Text('Error: ${state.message}'));
        }

        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Search for Star Wars characters'),
            SizedBox(height: 8),
            Text(
              'Try "Luke", "Darth", or "Leia"',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return buildResults(context);
  }
}
