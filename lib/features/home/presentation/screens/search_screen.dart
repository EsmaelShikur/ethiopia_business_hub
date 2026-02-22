// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
// ignore: unused_import
import '../../../../core/router/app_router.dart';
import '../../../../services/business_service.dart';
import '../../../../models/models.dart';
import '../widgets/business_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String? initialQuery;
  final String? initialCategory;

  const SearchScreen({
    super.key,
    this.initialQuery,
    this.initialCategory,
  });

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  String? _selectedCity;
  double? _minRating;
  String _sortBy = 'ratingAverage';
  bool _isLoading = false;
  List<BusinessModel> _results = [];
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _searchCtrl.text = widget.initialQuery!;
    }
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory;
    }
    if (widget.initialQuery != null || widget.initialCategory != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final results = await ref.read(businessServiceProvider).searchBusinesses(
            query: _searchCtrl.text.trim().isEmpty
                ? null
                : _searchCtrl.text.trim(),
            category: _selectedCategory,
            city: _selectedCity,
            minRating: _minRating,
            sortBy: _sortBy,
          );

      setState(() => _results = results);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _FiltersSheet(
        selectedCategory: _selectedCategory,
        selectedCity: _selectedCity,
        minRating: _minRating,
        sortBy: _sortBy,
        onApply: (category, city, minRating, sortBy) {
          setState(() {
            _selectedCategory = category;
            _selectedCity = city;
            _minRating = minRating;
            _sortBy = sortBy;
          });
          Navigator.pop(context);
          _search();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFilters = _selectedCategory != null ||
        _selectedCity != null ||
        _minRating != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: widget.initialQuery == null &&
                          widget.initialCategory == null,
                      decoration: InputDecoration(
                        hintText: 'Search businesses...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _search(),
                      onChanged: (v) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Filter button
                  GestureDetector(
                    onTap: _showFilters,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: hasFilters
                            ? AppTheme.primaryGreen
                            : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color:
                            hasFilters ? Colors.white : AppTheme.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Active filters row
            if (hasFilters) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    if (_selectedCategory != null)
                      _FilterBadge(
                        label: AppConstants.categories.firstWhere(
                            (c) => c['id'] == _selectedCategory,
                            orElse: () =>
                                {'name': _selectedCategory!})['name']!,
                        onRemove: () {
                          setState(() => _selectedCategory = null);
                          _search();
                        },
                      ),
                    if (_selectedCity != null)
                      _FilterBadge(
                        label: _selectedCity!,
                        onRemove: () {
                          setState(() => _selectedCity = null);
                          _search();
                        },
                      ),
                    if (_minRating != null)
                      _FilterBadge(
                        label: '${_minRating!.toStringAsFixed(0)}+ ⭐',
                        onRemove: () {
                          setState(() => _minRating = null);
                          _search();
                        },
                      ),
                  ],
                ),
              ),
            ],

            // Results
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : !_hasSearched
                      ? _buildEmptyState()
                      : _results.isEmpty
                          ? _buildNoResults()
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              itemCount: _results.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, i) => BusinessCard(
                                business: _results[i],
                                onTap: () => context.push(
                                  '/business/${_results[i].id}',
                                ),
                              ).animate().fadeIn(delay: (i * 50).ms),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🔍', style: TextStyle(fontSize: 64)),
          SizedBox(height: 16),
          Text(
            'Search for Businesses',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Find restaurants, shops, services\nand more across Ethiopia',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('😔', style: TextStyle(fontSize: 64)),
          SizedBox(height: 16),
          Text(
            'No Results Found',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try different keywords\nor adjust your filters',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBadge extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _FilterBadge({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child:
                const Icon(Icons.close, size: 14, color: AppTheme.primaryGreen),
          ),
        ],
      ),
    );
  }
}

class _FiltersSheet extends StatefulWidget {
  final String? selectedCategory;
  final String? selectedCity;
  final double? minRating;
  final String sortBy;
  final Function(String?, String?, double?, String) onApply;

  const _FiltersSheet({
    this.selectedCategory,
    this.selectedCity,
    this.minRating,
    required this.sortBy,
    required this.onApply,
  });

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late String? _category;
  late String? _city;
  late double? _minRating;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _category = widget.selectedCategory;
    _city = widget.selectedCity;
    _minRating = widget.minRating;
    _sortBy = widget.sortBy;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filters & Sort',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _category = null;
                        _city = null;
                        _minRating = null;
                        _sortBy = 'ratingAverage';
                      });
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(24),
                children: [
                  // Sort by
                  const Text(
                    'Sort By',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      _SortChip(
                          label: 'Top Rated',
                          value: 'ratingAverage',
                          selected: _sortBy == 'ratingAverage',
                          onTap: () =>
                              setState(() => _sortBy = 'ratingAverage')),
                      _SortChip(
                          label: 'Newest',
                          value: 'createdAt',
                          selected: _sortBy == 'createdAt',
                          onTap: () => setState(() => _sortBy = 'createdAt')),
                      _SortChip(
                          label: 'Name',
                          value: 'name',
                          selected: _sortBy == 'name',
                          onTap: () => setState(() => _sortBy = 'name')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Category filter
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.categories.map((cat) {
                      return _SortChip(
                        label: '${cat['icon']} ${cat['name']}',
                        value: cat['id']!,
                        selected: _category == cat['id'],
                        onTap: () => setState(() {
                          _category = _category == cat['id'] ? null : cat['id'];
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // City filter
                  const Text(
                    'City',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _city,
                    decoration: const InputDecoration(
                      hintText: 'Select city',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All cities'),
                      ),
                      ...AppConstants.cities.map((city) => DropdownMenuItem(
                            value: city,
                            child: Text(city),
                          )),
                    ],
                    onChanged: (v) => setState(() => _city = v),
                  ),
                  const SizedBox(height: 24),

                  // Min rating
                  const Text(
                    'Minimum Rating',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [1.0, 2.0, 3.0, 4.0].map((r) {
                      return _SortChip(
                        label: '$r+ ⭐',
                        value: r.toString(),
                        selected: _minRating == r,
                        onTap: () => setState(() {
                          _minRating = _minRating == r ? null : r;
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 40),

                  ElevatedButton(
                    onPressed: () =>
                        widget.onApply(_category, _city, _minRating, _sortBy),
                    child: const Text('Apply Filters'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryGreen : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
