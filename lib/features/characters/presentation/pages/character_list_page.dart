import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/character.dart';
import '../cubit/character_cubit.dart';
import '../cubit/character_state.dart';
import '../widgets/character_card.dart';
import '../widgets/character_search_delegate.dart';
import 'character_detail_page.dart';

/// Main page displaying the list of Star Wars characters.
class CharacterListPage extends StatefulWidget {
  const CharacterListPage({super.key});

  @override
  State<CharacterListPage> createState() => _CharacterListPageState();
}

class _CharacterListPageState extends State<CharacterListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<CharacterCubit>().loadMoreCharacters();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _navigateToDetail(BuildContext context, Character character) async {
    final cubit = context.read<CharacterCubit>();
    cubit.fetchCharacterDetail(character.id);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const CharacterDetailPage(),
        ),
      ),
    );
    // Restore list state after returning from detail page
    cubit.fetchCharacters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('⚔️ ', style: TextStyle(fontSize: 24)),
            Text('Star Wars Explorer'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final cubit = context.read<CharacterCubit>();
              final result = await showSearch<Character?>(
                context: context,
                delegate: CharacterSearchDelegate(cubit: cubit),
              );
              if (result != null && context.mounted) {
                _navigateToDetail(context, result);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              context.read<CharacterCubit>().fetchFavorites();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<CharacterCubit>().fetchCharacters();
            },
          ),
        ],
      ),
      body: BlocBuilder<CharacterCubit, CharacterState>(
        builder: (context, state) {
          if (state is CharacterInitial) {
            return const Center(child: Text('Press refresh to load characters'));
          }

          if (state is CharacterLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CharacterListLoaded) {
            return _buildCharacterList(context, state);
          }

          if (state is CharacterSearchLoaded) {
            return _buildSearchResults(context, state);
          }

          if (state is CharacterFavoritesLoaded) {
            return _buildFavoritesList(context, state);
          }

          if (state is CharacterError) {
            return _buildErrorState(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildCharacterList(BuildContext context, CharacterListLoaded state) {
    if (state.characters.isEmpty) {
      return const Center(child: Text('No characters found.'));
    }

    return RefreshIndicator(
      onRefresh: () => context.read<CharacterCubit>().fetchCharacters(),
      child: ListView.builder(
        controller: _scrollController,
        itemCount: state.hasReachedMax
            ? state.characters.length
            : state.characters.length + 1,
        itemBuilder: (context, index) {
          if (index >= state.characters.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final character = state.characters[index];
          return CharacterCard(
            character: character,
            onTap: () => _navigateToDetail(context, character),
          );
        },
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, CharacterSearchLoaded state) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.amber.shade50,
          child: Row(
            children: [
              const Icon(Icons.search, size: 18),
              const SizedBox(width: 8),
              Text('Search results for "${state.query}"'),
              const Spacer(),
              TextButton(
                onPressed: () => context.read<CharacterCubit>().fetchCharacters(),
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.results.isEmpty
              ? const Center(child: Text('No results found'))
              : ListView.builder(
                  itemCount: state.results.length,
                  itemBuilder: (context, index) {
                    final character = state.results[index];
                    return CharacterCard(
                      character: character,
                      onTap: () => _navigateToDetail(context, character),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFavoritesList(BuildContext context, CharacterFavoritesLoaded state) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.red.shade50,
          child: Row(
            children: [
              const Icon(Icons.favorite, size: 18, color: Colors.red),
              const SizedBox(width: 8),
              Text('${state.favorites.length} Favorites'),
              const Spacer(),
              TextButton(
                onPressed: () => context.read<CharacterCubit>().fetchCharacters(),
                child: const Text('Back to All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.favorites.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No favorites yet'),
                      Text(
                        'Tap the heart icon on a character to add them.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: state.favorites.length,
                  itemBuilder: (context, index) {
                    final character = state.favorites[index];
                    return CharacterCard(
                      character: character,
                      onTap: () => _navigateToDetail(context, character),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, CharacterError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.read<CharacterCubit>().fetchCharacters(),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
