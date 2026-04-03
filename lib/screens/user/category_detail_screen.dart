import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/models/game.dart';
import 'package:the_game_award/models/vote.dart';
import 'package:the_game_award/providers/auth_provider.dart';
import 'package:the_game_award/services/category_service.dart';
import 'package:the_game_award/services/vote_service.dart';
import 'package:the_game_award/theme.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryId;

  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  final CategoryService _categoryService = CategoryService();
  final VoteService _voteService = VoteService();

  model.Category? _category;
  List<model.Category> _allCategories = [];
  List<Game> _games = [];
  Map<int, int> _voteCounts = {};
  Vote? _userVote;
  bool _isLoading = true;
  int _currentCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // Carregar todas as categorias
    _allCategories = await _categoryService.getAllCategories();

    final categoryId = int.parse(widget.categoryId);
    _category = await _categoryService.getCategoryById(categoryId);

    // Encontrar índice da categoria atual
    _currentCategoryIndex = _allCategories.indexWhere(
      (c) => c.id == categoryId,
    );

    _games = await _categoryService.getCategoryGames(categoryId);
    _voteCounts = await _categoryService.getCategoryVoteCounts(categoryId);

    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoggedIn) {
      _userVote = await _voteService.getUserVoteForCategory(
        authProvider.currentUser!.id!,
        categoryId,
      );
    }

    setState(() => _isLoading = false);
  }

  void _navigateToCategory(int index) {
    if (index >= 0 && index < _allCategories.length) {
      final newCategoryId = _allCategories[index].id.toString();
      context.pushReplacement('/user-categories/$newCategoryId');
    }
  }

  Future<void> _vote(Game game) async {
    final authProvider = context.read<AuthProvider>();

    if (!authProvider.isLoggedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Faça login para votar')));
      return;
    }

    final result = await _voteService.vote(
      authProvider.currentUser!.id!,
      int.parse(widget.categoryId),
      game.id!,
    );

    if (result != null) {
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voto registrado em "${game.name}"')),
        );
      }
    }
  }

  Future<void> _removeVote() async {
    final authProvider = context.read<AuthProvider>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover voto'),
        content: const Text('Deseja remover seu voto desta categoria?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _voteService.removeVote(
        authProvider.currentUser!.id!,
        int.parse(widget.categoryId),
      );
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Voto removido')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Lista ordenada apenas para o ranking TOP 3
    final sortedGames = List<Game>.from(_games);
    sortedGames.sort((a, b) {
      final votesA = _voteCounts[a.id] ?? 0;
      final votesB = _voteCounts[b.id] ?? 0;
      return votesB.compareTo(votesA);
    });

    // Lista original para exibição no grid (não ordenada)
    final displayGames = List<Game>.from(_games);

    final hasPrevious = _currentCategoryIndex > 0;
    final hasNext = _currentCategoryIndex < _allCategories.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1929),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1929),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () => context.go('/user-dashboard'),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/user-categories'),
            icon: const Icon(Icons.grid_view, color: Colors.white, size: 20),
            label: const Text(
              'VER TODAS AS CATEGORIAS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : displayGames.isEmpty
          ? const Center(
              child: Text(
                'Nenhum jogo nesta categoria',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.lg,
              ),
              children: [
                // Navegação entre categorias
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: hasPrevious
                          ? () => _navigateToCategory(_currentCategoryIndex - 1)
                          : null,
                      icon: Icon(
                        Icons.arrow_back_ios,
                        color: hasPrevious ? Colors.white : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    TextButton(
                      onPressed: hasPrevious
                          ? () => _navigateToCategory(_currentCategoryIndex - 1)
                          : null,
                      child: Text(
                        'ANTERIOR',
                        style: TextStyle(
                          color: hasPrevious
                              ? const Color(0xFF00D9FF)
                              : Colors.grey,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    TextButton(
                      onPressed: hasNext
                          ? () => _navigateToCategory(_currentCategoryIndex + 1)
                          : null,
                      child: Text(
                        'PRÓXIMO',
                        style: TextStyle(
                          color: hasNext
                              ? const Color(0xFF00D9FF)
                              : Colors.grey,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    IconButton(
                      onPressed: hasNext
                          ? () => _navigateToCategory(_currentCategoryIndex + 1)
                          : null,
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: hasNext ? Colors.white : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Título da categoria
                Text(
                  _category?.title.toUpperCase() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),

                // Descrição
                if (_category?.description != null)
                  Text(
                    _category!.description!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: AppSpacing.sm),

                // Status da votação
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _category!.isActive
                          ? Icons.event_available
                          : Icons.event_busy,
                      size: 18,
                      color: _category!.isActive
                          ? const Color(0xFF00D9FF)
                          : Colors.red,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _category!.isActive
                          ? 'Votação aberta até ${_formatDate(_category!.date)}'
                          : 'Votação encerrada',
                      style: TextStyle(
                        color: _category!.isActive
                            ? const Color(0xFF00D9FF)
                            : Colors.red,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                // Grid de jogos
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Calcula quantidade de colunas baseado na largura
                    int crossAxisCount;
                    if (constraints.maxWidth < 600) {
                      crossAxisCount = 2;
                    } else if (constraints.maxWidth < 900) {
                      crossAxisCount = 3;
                    } else if (constraints.maxWidth < 1200) {
                      crossAxisCount = 4;
                    } else {
                      crossAxisCount = 5;
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisExtent: 480,
                        crossAxisSpacing: AppSpacing.lg,
                        mainAxisSpacing: 48.0,
                      ),
                      itemCount: displayGames.length,
                      itemBuilder: (context, index) {
                        final game = displayGames[index];
                        final voteCount = _voteCounts[game.id] ?? 0;
                        final isUserVote = _userVote?.voteGameId == game.id;

                        return GameCard(
                          game: game,
                          voteCount: voteCount,
                          isUserVote: isUserVote,
                          canVote:
                              authProvider.isLoggedIn && _category!.isActive,
                          isLoggedIn: authProvider.isLoggedIn,
                          isActiveCategory: _category!.isActive,
                          onVote: () => _vote(game),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: AppSpacing.xxl),
                const SizedBox(height: AppSpacing.xxl),

                // Ranking Top 3 no final
                if (sortedGames.isNotEmpty) ...[
                  const Text(
                    'TOP 3',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xxl,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF1A237E).withOpacity(0.3),
                          const Color(0xFF4A148C).withOpacity(0.3),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // 2º Lugar
                        if (sortedGames.length >= 2)
                          Expanded(
                            child: _buildPodiumPosition(
                              context,
                              game: sortedGames[1],
                              position: 2,
                              votes: _voteCounts[sortedGames[1].id] ?? 0,
                              height: 100,
                              color: const Color(0xFFC0C0C0),
                            ),
                          ),
                        const SizedBox(width: AppSpacing.xs),
                        // 1º Lugar
                        if (sortedGames.isNotEmpty)
                          Expanded(
                            child: _buildPodiumPosition(
                              context,
                              game: sortedGames[0],
                              position: 1,
                              votes: _voteCounts[sortedGames[0].id] ?? 0,
                              height: 130,
                              color: const Color(0xFFFFD700),
                            ),
                          ),
                        const SizedBox(width: AppSpacing.xs),
                        // 3º Lugar
                        if (sortedGames.length >= 3)
                          Expanded(
                            child: _buildPodiumPosition(
                              context,
                              game: sortedGames[2],
                              position: 3,
                              votes: _voteCounts[sortedGames[2].id] ?? 0,
                              height: 80,
                              color: const Color(0xFFCD7F32),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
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

  Widget _buildPodiumPosition(
    BuildContext context, {
    required Game game,
    required int position,
    required int votes,
    required double height,
    required Color color,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calcula tamanhos responsivos baseado na largura disponível
        final double medalSize = constraints.maxWidth > 100 ? 56 : 48;
        final double fontSize = constraints.maxWidth > 100 ? 20 : 18;
        final double votesFontSize = constraints.maxWidth > 100 ? 28 : 24;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: medalSize,
              height: medalSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 12,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$position°',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              height: height,
              decoration: BoxDecoration(
                color: color.withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.md),
                ),
                border: Border.all(color: color, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$votes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: votesFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      votes == 1 ? 'voto' : 'votos',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              game.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.fade,
            ),
          ],
        );
      },
    );
  }
}

class GameCard extends StatelessWidget {
  final Game game;
  final int voteCount;
  final bool isUserVote;
  final bool canVote;
  final bool isLoggedIn;
  final bool isActiveCategory;
  final VoidCallback onVote;

  const GameCard({
    super.key,
    required this.game,
    required this.voteCount,
    required this.isUserVote,
    required this.canVote,
    required this.isLoggedIn,
    required this.isActiveCategory,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.transparent,
      elevation: 0,

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Imagem do jogo
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: game.imageUrl != null && game.imageUrl!.isNotEmpty
                    ? Image.network(
                        game.imageUrl!,
                        width: double.infinity,
                        height: 340,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: double.infinity,
                          height: 340,
                          color: Colors.grey[800],
                          child: const Icon(
                            Icons.videogame_asset,
                            size: 60,
                            color: Colors.white38,
                          ),
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        height: 340,
                        color: Colors.grey[800],
                        child: const Icon(
                          Icons.videogame_asset,
                          size: 60,
                          color: Colors.white38,
                        ),
                      ),
              ),
              if (isUserVote)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00D9FF),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'SEU VOTO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Botão de votar
          if (!isActiveCategory)
            // Votação encerrada
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: Colors.white12),
              ),
              child: const Text(
                'VOTAÇÃO ENCERRADA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white38,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else if (!isLoggedIn)
            // Não logado - redirecionar para login
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.go('/');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    side: const BorderSide(color: Colors.white24),
                  ),
                ),
                child: const Text(
                  'LOGUE PARA VOTAR',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            // Logado e categoria ativa - pode votar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onVote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isUserVote
                      ? const Color(0xFF00D9FF)
                      : Colors.white.withOpacity(0.1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    side: const BorderSide(color: Colors.white24),
                  ),
                ),
                child: Text(
                  'VOTAR',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isUserVote ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),

          const SizedBox(height: AppSpacing.sm),

          // Nome do jogo
          Text(
            game.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.fade,
          ),

          const SizedBox(height: AppSpacing.xs),

          // Contagem de votos
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.how_to_vote, size: 14, color: Color(0xFF00D9FF)),
              const SizedBox(width: 4),
              Text(
                '$voteCount ${voteCount == 1 ? 'voto' : 'votos'}',
                style: const TextStyle(
                  color: Color(0xFF00D9FF),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
