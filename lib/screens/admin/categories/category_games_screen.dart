import 'package:flutter/material.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/services/category_service.dart';
import 'package:the_game_award/services/game_service.dart';
import 'package:the_game_award/theme.dart';

class CategoryGamesScreen extends StatefulWidget {
  final String categoryId;

  const CategoryGamesScreen({super.key, required this.categoryId});

  @override
  State<CategoryGamesScreen> createState() => _CategoryGamesScreenState();
}

class _CategoryGamesScreenState extends State<CategoryGamesScreen> {
  final CategoryService _categoryService = CategoryService();
  final GameService _gameService = GameService();
  
  model.Category? _category;
  List<Game> _categoryGames = [];
  List<Game> _allGames = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _category = await _categoryService.getCategoryById(int.parse(widget.categoryId));
    _categoryGames = await _categoryService.getCategoryGames(int.parse(widget.categoryId));
    _allGames = await _gameService.getAllGames();
    setState(() => _isLoading = false);
  }

  Future<void> _addGame() async {
    final availableGames = _allGames
        .where((game) => !_categoryGames.any((cg) => cg.id == game.id))
        .toList();

    if (availableGames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos os jogos já foram adicionados')),
      );
      return;
    }

    final selectedGame = await showDialog<Game>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Jogo'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: availableGames.length,
            itemBuilder: (context, index) {
              final game = availableGames[index];
              return ListTile(
                title: Text(game.name),
                subtitle: Text(game.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.pop(context, game),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );

    if (selectedGame != null) {
      await _categoryService.addGameToCategory(
        int.parse(widget.categoryId),
        selectedGame.id!,
      );
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogo adicionado com sucesso')),
        );
      }
    }
  }

  Future<void> _removeGame(Game game) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar remoção'),
        content: Text('Remover "${game.name}" desta categoria?'),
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
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _categoryService.removeGameFromCategory(
        int.parse(widget.categoryId),
        game.id!,
      );
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogo removido da categoria')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_category?.title ?? 'Jogos da Categoria'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGame,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Jogo'),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _categoryGames.isEmpty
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
                    'Nenhum jogo nesta categoria',
                    style: context.textStyles.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Adicione jogos usando o botão abaixo',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: AppSpacing.paddingLg,
              itemCount: _categoryGames.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final game = _categoryGames[index];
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
                    subtitle: Text(
                      game.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle),
                      onPressed: () => _removeGame(game),
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
