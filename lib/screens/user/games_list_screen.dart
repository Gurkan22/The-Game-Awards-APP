import 'package:flutter/material.dart';
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/models/genre.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/services/game_service.dart';
import 'package:the_game_award/services/genre_service.dart';
import 'package:the_game_award/services/category_service.dart';
import 'package:the_game_award/theme.dart';

class GamesListScreen extends StatefulWidget {
  const GamesListScreen({super.key});

  @override
  State<GamesListScreen> createState() => _GamesListScreenState();
}

class _GamesListScreenState extends State<GamesListScreen> {
  final GameService _gameService = GameService();
  final GenreService _genreService = GenreService();
  final CategoryService _categoryService = CategoryService();
  final TextEditingController _searchController = TextEditingController();

  List<Game> _allGames = [];
  List<Game> _filteredGames = [];
  List<Genre> _genres = [];
  List<model.Category> _allCategories = [];
  int? _selectedGenreId;
  int? _expandedGameId;
  Map<int, List<model.Category>> _gameCategories = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _allGames = await _gameService.getAllGames();
    _genres = await _genreService.getAllGenres();
    _allCategories = await _categoryService.getAllCategories();
    _filteredGames = _allGames;
    setState(() => _isLoading = false);
  }

  Future<void> _loadGameCategories(int gameId) async {
    if (_gameCategories.containsKey(gameId)) return;

    final categories = <model.Category>[];
    for (final category in _allCategories) {
      final games = await _categoryService.getCategoryGames(category.id!);
      if (games.any((g) => g.id == gameId)) {
        categories.add(category);
      }
    }
    setState(() {
      _gameCategories[gameId] = categories;
    });
  }

  void _filterGames() {
    setState(() {
      _filteredGames = _allGames.where((game) {
        final matchesSearch = game.name.toLowerCase().contains(
          _searchController.text.toLowerCase(),
        );
        final matchesGenre =
            _selectedGenreId == null ||
            game.genreIds.contains(_selectedGenreId);
        return matchesSearch && matchesGenre;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todos os Jogos')),
      body: Column(
        children: [
          Container(
            padding: AppSpacing.paddingMd,
            color: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar jogos...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _filterGames();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (_) => _filterGames(),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredGames.isEmpty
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
                          'Nenhum jogo encontrado',
                          style: context.textStyles.titleLarge,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: AppSpacing.paddingLg,
                    itemCount: _filteredGames.length,
                    itemBuilder: (context, index) {
                      final game = _filteredGames[index];
                      final isExpanded = _expandedGameId == game.id;
                      final genres = _genres
                          .where((g) => game.genreIds.contains(g.id))
                          .map((g) => g.name)
                          .join(', ');
                      final categories = _gameCategories[game.id] ?? [];

                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () async {
                                if (!isExpanded && game.id != null) {
                                  await _loadGameCategories(game.id!);
                                }
                                setState(() {
                                  _expandedGameId = isExpanded ? null : game.id;
                                });
                              },
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              child: Padding(
                                padding: AppSpacing.paddingMd,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      child:
                                          game.imageUrl != null &&
                                              game.imageUrl!.isNotEmpty
                                          ? Image.network(
                                              game.imageUrl!,
                                              width: 80,
                                              height: 110,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Container(
                                                    width: 80,
                                                    height: 110,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .surfaceContainerHighest,
                                                    child: Icon(
                                                      Icons.videogame_asset,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                            )
                                          : Container(
                                              width: 80,
                                              height: 110,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primaryContainer,
                                              child: Icon(
                                                Icons.videogame_asset,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            game.name,
                                            style: context
                                                .textStyles
                                                .titleMedium
                                                ?.semiBold,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            game.description,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: context.textStyles.bodySmall
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isExpanded
                                          ? Icons.expand_less
                                          : Icons.expand_more,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isExpanded)
                              Container(
                                width: double.infinity,
                                padding: AppSpacing.paddingLg,
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.3),
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(AppRadius.md),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Imagem maior
                                    Center(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                        child:
                                            game.imageUrl != null &&
                                                game.imageUrl!.isNotEmpty
                                            ? Image.network(
                                                game.imageUrl!,
                                                width: 200,
                                                height: 280,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
                                                      width: 200,
                                                      height: 280,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .surfaceContainerHighest,
                                                      child: Icon(
                                                        Icons.videogame_asset,
                                                        size: 80,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                              )
                                            : Container(
                                                width: 200,
                                                height: 280,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primaryContainer,
                                                child: Icon(
                                                  Icons.videogame_asset,
                                                  size: 80,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onPrimaryContainer,
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Título maior
                                    Text(
                                      game.name,
                                      style: context.textStyles.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),

                                    // Descrição completa
                                    Text(
                                      'Descrição',
                                      style: context
                                          .textStyles
                                          .titleSmall
                                          ?.semiBold,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      game.description,
                                      style: context.textStyles.bodyMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.md),

                                    // Data de lançamento
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        Text(
                                          'Lançamento: ',
                                          style: context
                                              .textStyles
                                              .titleSmall
                                              ?.semiBold,
                                        ),
                                        Text(
                                          _formatDate(game.releaseDate),
                                          style: context.textStyles.bodyMedium,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),

                                    // Gêneros
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.category,
                                          size: 16,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        Text(
                                          'Gêneros: ',
                                          style: context
                                              .textStyles
                                              .titleSmall
                                              ?.semiBold,
                                        ),
                                        Expanded(
                                          child: Text(
                                            genres.isEmpty
                                                ? 'Não especificado'
                                                : genres,
                                            style:
                                                context.textStyles.bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.md),

                                    // Categorias concorridas
                                    Text(
                                      'Categorias Concorridas',
                                      style: context
                                          .textStyles
                                          .titleSmall
                                          ?.semiBold,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    if (categories.isEmpty)
                                      Text(
                                        'Não está concorrendo em nenhuma categoria',
                                        style: context.textStyles.bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                            ),
                                      )
                                    else
                                      Wrap(
                                        spacing: AppSpacing.sm,
                                        runSpacing: AppSpacing.sm,
                                        children: categories.map((category) {
                                          return Chip(
                                            avatar: Icon(
                                              Icons.emoji_events,
                                              size: 16,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                            label: Text(
                                              category.title,
                                              style:
                                                  context.textStyles.bodySmall,
                                            ),
                                            backgroundColor: Theme.of(
                                              context,
                                            ).colorScheme.primaryContainer,
                                            side: BorderSide(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              width: 1,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    final date = DateTime.tryParse(dateStr);
    if (date != null) {
      return '${date.day}/${date.month}/${date.year}';
    }
    return dateStr;
  }
}
