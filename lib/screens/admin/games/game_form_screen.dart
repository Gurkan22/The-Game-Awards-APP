import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/models/genre.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/providers/auth_provider.dart';
import 'package:the_game_award/services/game_service.dart';
import 'package:the_game_award/services/genre_service.dart';
import 'package:the_game_award/services/category_service.dart';
import 'package:the_game_award/theme.dart';

class GameFormScreen extends StatefulWidget {
  final String? gameId;

  const GameFormScreen({super.key, this.gameId});

  @override
  State<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends State<GameFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final GameService _gameService = GameService();
  final GenreService _genreService = GenreService();
  final CategoryService _categoryService = CategoryService();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _releaseDateController = TextEditingController();
  final _imageUrlController = TextEditingController();

  List<Genre> _genres = [];
  List<model.Category> _categories = [];
  List<int> _selectedGenreIds = [];
  List<int> _selectedCategoryIds = [];
  bool _isLoading = false;
  Game? _existingGame;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _releaseDateController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _genres = await _genreService.getAllGenres();
    _categories = await _categoryService.getAllCategories();

    if (widget.gameId != null) {
      _existingGame = await _gameService.getGameById(int.parse(widget.gameId!));
      if (_existingGame != null) {
        _nameController.text = _existingGame!.name;
        _descriptionController.text = _existingGame!.description;
        _releaseDateController.text = _existingGame!.releaseDate;
        _imageUrlController.text = _existingGame!.imageUrl ?? '';
        _selectedGenreIds = List.from(_existingGame!.genreIds);

        // Load categories for this game
        for (final category in _categories) {
          final games = await _categoryService.getCategoryGames(category.id!);
          if (games.any((g) => g.id == _existingGame!.id)) {
            _selectedCategoryIds.add(category.id!);
          }
        }
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (date != null) {
      _releaseDateController.text = date.toIso8601String().split('T')[0];
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGenreIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione pelo menos um gênero')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final game = Game(
      id: _existingGame?.id,
      userId: authProvider.currentUser!.id!,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      releaseDate: _releaseDateController.text,
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
      genreIds: _selectedGenreIds,
    );

    setState(() => _isLoading = true);

    bool success = false;
    int? gameId;

    if (_existingGame == null) {
      // Criar novo jogo
      final newGame = await _gameService.createGame(game);
      if (newGame != null) {
        success = true;
        gameId = newGame.id!;
      }
    } else {
      // Atualizar jogo existente
      success = await _gameService.updateGame(game);
      gameId = _existingGame!.id!;
    }

    // Associate game with selected categories
    if (success && gameId != null) {
      // Get current categories for this game
      final currentCategories = <int>[];
      for (final category in _categories) {
        final games = await _categoryService.getCategoryGames(category.id!);
        if (games.any((g) => g.id == gameId)) {
          currentCategories.add(category.id!);
        }
      }

      // Remove from unselected categories
      for (final categoryId in currentCategories) {
        if (!_selectedCategoryIds.contains(categoryId)) {
          await _categoryService.removeGameFromCategory(categoryId, gameId);
        }
      }

      // Add to selected categories
      for (final categoryId in _selectedCategoryIds) {
        if (!currentCategories.contains(categoryId)) {
          await _categoryService.addGameToCategory(categoryId, gameId);
        }
      }
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _existingGame == null
                ? 'Jogo criado com sucesso'
                : 'Jogo atualizado com sucesso',
          ),
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao salvar jogo. Nome já existe?')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_existingGame == null ? 'Novo Jogo' : 'Editar Jogo'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nome do Jogo',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Digite o nome do jogo';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Descrição',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Digite a descrição';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _releaseDateController,
                      decoration: InputDecoration(
                        labelText: 'Data de Lançamento',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: _selectDate,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      readOnly: true,
                      onTap: _selectDate,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Selecione a data';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _imageUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL da Imagem',
                        hintText: 'https://exemplo.com/imagem.jpg',
                        prefixIcon: const Icon(Icons.image),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Gêneros',
                      style: context.textStyles.titleMedium?.semiBold,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _genres.map((genre) {
                        final isSelected = _selectedGenreIds.contains(genre.id);
                        return FilterChip(
                          label: Text(genre.name),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedGenreIds.add(genre.id!);
                              } else {
                                _selectedGenreIds.remove(genre.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Categorias de Premiação',
                      style: context.textStyles.titleMedium?.semiBold,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Selecione as categorias em que este jogo irá concorrer',
                      style: context.textStyles.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_categories.isEmpty)
                      Container(
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Nenhuma categoria criada ainda',
                                style: context.textStyles.bodyMedium?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._categories.map((category) {
                        final isSelected = _selectedCategoryIds.contains(
                          category.id,
                        );
                        return CheckboxListTile(
                          title: Text(category.title),
                          subtitle: Text(
                            category.description ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          value: isSelected,
                          onChanged: (selected) {
                            setState(() {
                              if (selected == true) {
                                _selectedCategoryIds.add(category.id!);
                              } else {
                                _selectedCategoryIds.remove(category.id);
                              }
                            });
                          },
                          secondary: Icon(
                            category.isActive
                                ? Icons.emoji_events
                                : Icons.event_busy,
                            color: category.isActive
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                          ),
                        );
                      }),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        _existingGame == null
                            ? 'Criar Jogo'
                            : 'Salvar Alterações',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
