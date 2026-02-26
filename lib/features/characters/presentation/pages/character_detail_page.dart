import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/character.dart';
import '../cubit/character_cubit.dart';
import '../cubit/character_state.dart';

/// Detail page for a single Star Wars character.
class CharacterDetailPage extends StatelessWidget {
  const CharacterDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Character Detail'),
        actions: [
          BlocBuilder<CharacterCubit, CharacterState>(
            builder: (context, state) {
              if (state is CharacterDetailLoaded) {
                return IconButton(
                  icon: Icon(
                    state.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: state.isFavorite ? Colors.red : null,
                  ),
                  onPressed: () {
                    context.read<CharacterCubit>().toggleFav(state.character);
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<CharacterCubit, CharacterState>(
        builder: (context, state) {
          if (state is CharacterLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CharacterDetailLoaded) {
            return _buildDetail(context, state.character, state.isFavorite);
          }

          if (state is CharacterError) {
            return Center(child: Text('Error: ${state.message}'));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, Character character, bool isFavorite) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Hero(
                    tag: 'character-${character.id}',
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.blue.shade700,
                      child: Text(
                        character.name.isNotEmpty ? character.name[0] : '?',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          character.name,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${character.gender} • Born ${character.birthYear}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                        if (isFavorite) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.favorite, size: 14, color: Colors.red),
                                SizedBox(width: 4),
                                Text('Favorite', style: TextStyle(fontSize: 12, color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Physical Attributes
          _SectionTitle(title: 'Physical Attributes'),
          const SizedBox(height: 8),
          _AttributeGrid(attributes: {
            'Height': '${character.height} cm',
            'Mass': '${character.mass} kg',
            'Hair Color': character.hairColor,
            'Skin Color': character.skinColor,
            'Eye Color': character.eyeColor,
          }),
          const SizedBox(height: 20),

          // Films
          if (character.films.isNotEmpty) ...[
            _SectionTitle(title: 'Films (${character.films.length})'),
            const SizedBox(height: 8),
            _UrlChipList(urls: character.films, icon: Icons.movie),
            const SizedBox(height: 20),
          ],

          // Vehicles
          if (character.vehicles.isNotEmpty) ...[
            _SectionTitle(title: 'Vehicles (${character.vehicles.length})'),
            const SizedBox(height: 8),
            _UrlChipList(urls: character.vehicles, icon: Icons.directions_car),
            const SizedBox(height: 20),
          ],

          // Starships
          if (character.starships.isNotEmpty) ...[
            _SectionTitle(title: 'Starships (${character.starships.length})'),
            const SizedBox(height: 8),
            _UrlChipList(urls: character.starships, icon: Icons.rocket_launch),
            const SizedBox(height: 20),
          ],

          // Raw Data
          _SectionTitle(title: 'API URL'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              character.url,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
    );
  }
}

class _AttributeGrid extends StatelessWidget {
  final Map<String, String> attributes;
  const _AttributeGrid({required this.attributes});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: attributes.entries.map((entry) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blue.shade100),
          ),
          child: Column(
            children: [
              Text(
                entry.key,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                entry.value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _UrlChipList extends StatelessWidget {
  final List<String> urls;
  final IconData icon;
  const _UrlChipList({required this.urls, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: urls.asMap().entries.map((entry) {
        return Chip(
          avatar: Icon(icon, size: 16),
          label: Text('#${entry.key + 1}'),
        );
      }).toList(),
    );
  }
}
