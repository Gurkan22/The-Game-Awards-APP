import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_game_award/models/category.dart' as model;
import 'package:the_game_award/services/category_service.dart';
import 'package:the_game_award/theme.dart';

class CategoriesListScreen extends StatefulWidget {
  const CategoriesListScreen({super.key});

  @override
  State<CategoriesListScreen> createState() => _CategoriesListScreenState();
}

class _CategoriesListScreenState extends State<CategoriesListScreen> {
  final CategoryService _categoryService = CategoryService();
  List<model.Category> _categories = [];
  bool _showOnlyActive = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    final categories = await _categoryService.getAllCategories(
      activeOnly: _showOnlyActive,
    );
    setState(() {
      _categories = categories;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Nenhuma categoria encontrada',
                    style: context.textStyles.titleLarge,
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadCategories,
              child: ListView.builder(
                padding: AppSpacing.paddingLg,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final date = DateTime.tryParse(category.date);
                  final dateStr = date != null
                      ? '${date.day}/${date.month}/${date.year}'
                      : category.date;
                  final isExpired = !category.isActive;

                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: InkWell(
                      onTap: () =>
                          context.push('/user-categories/${category.id}'),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Padding(
                        padding: AppSpacing.paddingMd,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: isExpired
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.surfaceContainerHighest
                                        : Theme.of(context).colorScheme.primary
                                              .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                  child: Icon(
                                    isExpired
                                        ? Icons.event_busy
                                        : Icons.emoji_events,
                                    color: isExpired
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant
                                        : Theme.of(context).colorScheme.primary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              category.title,
                                              style: context
                                                  .textStyles
                                                  .titleMedium
                                                  ?.semiBold
                                                  ?.copyWith(
                                                    color: isExpired
                                                        ? Theme.of(context)
                                                              .colorScheme
                                                              .onSurfaceVariant
                                                        : null,
                                                  ),
                                            ),
                                          ),
                                          if (isExpired)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSpacing.sm,
                                                    vertical: AppSpacing.xs,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.errorContainer,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppRadius.sm,
                                                    ),
                                              ),
                                              child: Text(
                                                'ENCERRADA',
                                                style: context
                                                    .textStyles
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onErrorContainer,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Row(
                                        children: [
                                          Icon(
                                            isExpired
                                                ? Icons.event_busy
                                                : Icons.event_available,
                                            size: 14,
                                            color: isExpired
                                                ? Theme.of(
                                                    context,
                                                  ).colorScheme.error
                                                : Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Text(
                                            isExpired
                                                ? 'Encerrada em: $dateStr'
                                                : 'Válido até: $dateStr',
                                            style: context.textStyles.bodySmall
                                                ?.copyWith(
                                                  color: isExpired
                                                      ? Theme.of(
                                                          context,
                                                        ).colorScheme.error
                                                      : Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                            if (category.description != null &&
                                category.description!.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                category.description!,
                                style: context.textStyles.bodyMedium?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
