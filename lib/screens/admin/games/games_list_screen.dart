import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/models/genre.dart';
import 'package:the_game_award/services/game_service.dart';
import 'package:the_game_award/services/genre_service.dart';
import 'package:the_game_award/theme.dart';

class GamesListScreen extends StatefulWidget {
  const GamesListScreen({super.key});

  @override
  State<GamesListScreen> createState() => _GamesListScreenState();
}

class _GamesListScreenState extends State<GamesListScreen> {
  final GameService _gameService = GameService();
  final GenreService _genreService = GenreService();
  List<Game> _games = [];
  Map<int, Genre> _genresMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    setState(() => _isLoading = true);
    final games = await _gameService.getAllGames();
    final genres = await _genreService.getAllGenres();
    setState(() {
      _games = games;
      _genresMap = {for (var g in genres) g.id!: g};
      _isLoading = false;
    });
  }

  Future<void> _deleteGame(Game game) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja remover "${game.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _gameService.deleteGame(game.id!);
      _loadGames();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogo removido com sucesso')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciar Jogos'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/admin-games/form');
          _loadGames();
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Jogo'),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _games.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.videogame_asset_off,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Nenhum jogo cadastrado',
                    style: context.textStyles.titleLarge,
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: AppSpacing.paddingLg,
              itemCount: _games.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final game = _games[index];
                final genreNames = game.genreIds
                    .map((id) => _genresMap[id]?.name ?? '')
                    .where((name) => name.isNotEmpty)
                    .join(', ');

                return Card(
                  child: ListTile(
                    contentPadding: AppSpacing.paddingMd,
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.videogame_asset,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      game.name,
                      style: context.textStyles.titleMedium?.semiBold,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          game.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (genreNames.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            genreNames,
                            style: context.textStyles.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            await context.push('/admin-games/form/${game.id}');
                            _loadGames();
                          },
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteGame(game),
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
