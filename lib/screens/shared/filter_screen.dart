import 'package:flutter/material.dart';
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/models/genre.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/services/game_service.dart';
import 'package:the_game_award/services/genre_service.dart';
import 'package:the_game_award/services/category_service.dart';
import 'package:the_game_award/theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final GameService _gameService = GameService();
  final GenreService _genreService = GenreService();
  final CategoryService _categoryService = CategoryService();

  List<Genre> _genres = [];
  List<model.Category> _categories = [];
  List<Game> _searchResults = [];

  int? _selectedGenreId;
  int? _selectedCategoryId;
  int? _selectedPosition;

  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _loadFilters();
  }

  Future<void> _loadFilters() async {
    _genres = await _genreService.getAllGenres();
    _categories = await _categoryService.getAllCategories();
    setState(() {});
  }

  Future<void> _search() async {
    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    if (_selectedCategoryId != null) {
      final categoryGames = await _categoryService.getCategoryGames(
        _selectedCategoryId!,
      );

      if (_selectedGenreId != null) {
        _searchResults = categoryGames
            .where((game) => game.genreIds.contains(_selectedGenreId))
            .toList();
      } else {
        _searchResults = categoryGames;
      }

      if (_selectedPosition != null && _selectedPosition! > 0) {
        final voteCounts = await _categoryService.getCategoryVoteCounts(
          _selectedCategoryId!,
        );
        _searchResults.sort((a, b) {
          final votesA = voteCounts[a.id] ?? 0;
          final votesB = voteCounts[b.id] ?? 0;
          return votesB.compareTo(votesA);
        });

        if (_searchResults.length >= _selectedPosition!) {
          _searchResults = [_searchResults[_selectedPosition! - 1]];
        } else {
          _searchResults = [];
        }
      }
    } else if (_selectedGenreId != null) {
      _searchResults = await _gameService.searchGames(
        genreId: _selectedGenreId,
      );
    } else {
      _searchResults = await _gameService.getAllGames();
    }

    setState(() => _isLoading = false);
  }

  void _clearFilters() {
    setState(() {
      _selectedGenreId = null;
      _selectedCategoryId = null;
      _selectedPosition = null;
      _searchResults = [];
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filtrar Jogos')),
      body: Column(
        children: [
          Container(
            padding: AppSpacing.paddingLg,
            color: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filtros',
                  style: context.textStyles.titleMedium?.semiBold,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Categoria',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  items: [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text('Todas as categorias'),
                    ),
                    ..._categories.map(
                      (category) => DropdownMenuItem<int>(
                        value: category.id,
                        child: Text(category.title),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  value: _selectedGenreId,
                  decoration: InputDecoration(
                    labelText: 'Gênero',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  items: [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text('Todos os gêneros'),
                    ),
                    ..._genres.map(
                      (genre) => DropdownMenuItem<int>(
                        value: genre.id,
                        child: Text(genre.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedGenreId = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  value: _selectedPosition,
                  decoration: InputDecoration(
                    labelText: 'Posição na Categoria',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  items: const [
                    DropdownMenuItem<int>(
                      value: null,
                      child: Text('Todas as posições'),
                    ),
                    DropdownMenuItem<int>(value: 1, child: Text('1º Lugar')),
                    DropdownMenuItem<int>(value: 2, child: Text('2º Lugar')),
                    DropdownMenuItem<int>(value: 3, child: Text('3º Lugar')),
                  ],
                  onChanged: _selectedCategoryId == null
                      ? null
                      : (value) {
                          setState(() {
                            _selectedPosition = value;
                          });
                        },
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _search,
                        label: const Text('Filtrar'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: _clearFilters,
                      child: const Text('Limpar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : !_hasSearched
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.filter_list,
                          size: 80,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Use os filtros para buscar jogos',
                          style: context.textStyles.titleMedium?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : _searchResults.isEmpty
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
                : ListView.separated(
                    padding: AppSpacing.paddingLg,
                    itemCount: _searchResults.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final game = _searchResults[index];
                      return Card(
                        child: ListTile(
                          contentPadding: AppSpacing.paddingMd,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child:
                                game.imageUrl != null &&
                                    game.imageUrl!.isNotEmpty
                                ? Image.network(
                                    game.imageUrl!,
                                    width: 60,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              width: 60,
                                              height: 80,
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
                                  )
                                : Container(
                                    width: 60,
                                    height: 80,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                    child: Icon(
                                      Icons.videogame_asset,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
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
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Lançamento: ${game.releaseDate}',
                                style: context.textStyles.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
