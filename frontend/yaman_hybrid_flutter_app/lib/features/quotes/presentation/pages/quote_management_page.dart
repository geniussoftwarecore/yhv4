import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

import '../../data/models/quote_model.dart';
import '../providers/quote_provider.dart';
import '../widgets/quote_card.dart';
import 'quote_detail_page.dart';
import 'quote_create_page.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../shared/widgets/custom_search_bar.dart';
import '../../../../shared/widgets/custom_filter_chip.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class QuoteManagementPage extends StatefulWidget {
  const QuoteManagementPage({super.key});

  @override
  State<QuoteManagementPage> createState() => _QuoteManagementPageState();
}

class _QuoteManagementPageState extends State<QuoteManagementPage>
    with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  Timer? _searchDebounceTimer;

  String _selectedStatus = 'all';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isNavigating = false;
  bool _showAdvancedFilters = false;

  // Fixed: Unified status constants
  final List<String> _statusFilters = [
    'all',
    'draft',
    'sent',
    'approved', // Fixed: Changed from 'approved' to be consistent
    'rejected',
    'expired',
  ];

  final Map<String, String> _statusLabels = {
    'all': 'الكل',
    'draft': 'مسودة',
    'sent': 'مُرسل',
    'approved': 'معتمد',
    'rejected': 'مرفوض',
    'expired': 'منتهي الصلاحية',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadQuotes();
  }

  @override
  void dispose() {
    try {
      _isNavigating = true;
      _searchDebounceTimer?.cancel();
      _searchController.dispose();
      _tabController.dispose();
    } catch (e) {
      debugPrint('Error during QuoteManagementPage disposal: $e');
    } finally {
      super.dispose();
    }
  }

  /// Load quotes with error handling
  Future<void> _loadQuotes() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (!mounted) return;

      await Provider.of<QuoteProvider>(context, listen: false).loadQuotes(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
      );
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'خطأ في تحميل العروض: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Debounced search with 500ms delay
  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });

    _searchDebounceTimer?.cancel();

    if (query.isEmpty) {
      _loadQuotes();
    } else {
      _searchDebounceTimer = Timer(
        const Duration(milliseconds: 500),
        _loadQuotes,
      );
    }
  }

  /// Handle status filter change
  void _onStatusFilterChanged(String status) {
    setState(() {
      _selectedStatus = status;
    });
    _loadQuotes();
  }

  /// Refresh quotes with force reload
  Future<void> _refreshQuotes() async {
    if (!mounted || _isNavigating) {
      return;
    }

    final provider = Provider.of<QuoteProvider>(context, listen: false);
    await provider.refreshQuotes(
      status: _selectedStatus == 'all' ? null : _selectedStatus,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );
  }

  /// Navigate to create quote page
  void _navigateToCreateQuote() {
    if (_isNavigating || !mounted) {
      return;
    }

    _isNavigating = true;

    try {
      Navigator.of(context)
          .push(
            MaterialPageRoute(builder: (context) => const QuoteCreatePage()),
          )
          .then((result) {
            _isNavigating = false;

            if (!mounted) {
              return;
            }

            if (result != null) {
              _refreshQuotes();
            }
          })
          .catchError((e) {
            _isNavigating = false;
            debugPrint('Navigation error in _navigateToCreateQuote: $e');
          });
    } catch (e) {
      _isNavigating = false;
      debugPrint('Error navigating to create quote: $e');
    }
  }

  /// Navigate to quote detail page
  void _navigateToQuoteDetail(Quote quote) {
    if (_isNavigating || !mounted) {
      return;
    }

    _isNavigating = true;

    try {
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              builder: (context) => QuoteDetailPage(quote: quote),
            ),
          )
          .then((result) {
            _isNavigating = false;

            if (!mounted) {
              return;
            }

            if (result != null) {
              _refreshQuotes();
            }
          })
          .catchError((e) {
            _isNavigating = false;
            debugPrint('Navigation error in _navigateToQuoteDetail: $e');
          });
    } catch (e) {
      _isNavigating = false;
      debugPrint('Error navigating to quote detail: $e');
    }
  }

  /// Handle quote deletion
  void _deleteQuote(int quoteId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا العرض؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await Provider.of<QuoteProvider>(
                  context,
                  listen: false,
                ).deleteQuote(quoteId);
                if (mounted) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('تم حذف العرض بنجاح')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('خطأ في حذف العرض: $e')),
                  );
                }
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Handle batch deletion
  void _deleteSelectedQuotes() {
    final provider = Provider.of<QuoteProvider>(context, listen: false);
    final count = provider.selectionCount;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف العروض المحددة'),
        content: Text('هل أنت متأكد من حذف $count عرض؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await provider.deleteSelectedQuotes();
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('تم حذف $count عرض بنجاح')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('خطأ في حذف العروض: $e')),
                  );
                }
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Duplicate quote
  void _duplicateQuote(Quote quote) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نسخ العرض'),
        content: const Text('سيتم إنشاء نسخة من هذا العرض كمسودة جديدة'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await Provider.of<QuoteProvider>(
                  context,
                  listen: false,
                ).duplicateQuote(quote);
                if (mounted) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('تم نسخ العرض بنجاح')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('خطأ في نسخ العرض: $e')),
                  );
                }
              }
            },
            child: const Text('نسخ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'إدارة العروض',
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'العروض'),
            Tab(text: 'الإحصائيات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildQuotesTab(provider), _buildStatsTab(provider)],
      ),
      floatingActionButton: provider.hasSelection
          ? _buildBatchActionsFAB(provider)
          : FloatingActionButton(
              onPressed: _navigateToCreateQuote,
              tooltip: 'إنشاء عرض جديد',
              child: const Icon(Icons.add),
            ),
    );
  }

  /// Build FAB for batch operations
  Widget _buildBatchActionsFAB(QuoteProvider provider) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: 'delete_fab',
          onPressed: _deleteSelectedQuotes,
          backgroundColor: Colors.red,
          child: const Icon(Icons.delete),
        ),
        const SizedBox(height: 16),
        FloatingActionButton(
          heroTag: 'clear_fab',
          onPressed: () => provider.clearSelection(),
          backgroundColor: Colors.grey,
          child: const Icon(Icons.close),
        ),
      ],
    );
  }

  /// Build quotes tab
  Widget _buildQuotesTab(QuoteProvider provider) {
    return Column(
      children: [
        // Search and filters section
        Container(
          padding: const EdgeInsets.all(16.0),
          color: Theme.of(context).cardColor,
          child: Column(
            children: [
              CustomSearchBar(
                controller: _searchController,
                hintText: 'البحث برقم أو الوصف أو العميل...',
                onChanged: _onSearchChanged,
              ),
              const SizedBox(height: 12),

              // Status filters
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _statusFilters.length,
                  itemBuilder: (context, index) {
                    final status = _statusFilters[index];
                    final isSelected = _selectedStatus == status;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: CustomFilterChip(
                        label: _statusLabels[status]!,
                        isSelected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            _onStatusFilterChanged(status);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),

              // Advanced filters and sorting
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSortingDropdown(provider)),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.tune),
                      onPressed: () {
                        setState(() {
                          _showAdvancedFilters = !_showAdvancedFilters;
                        });
                      },
                    ),
                  ),
                ],
              ),

              // Selection info
              if (provider.hasSelection)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.blue.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'تم تحديد ${provider.selectionCount} عرض',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => provider.selectAllVisibleQuotes(),
                          child: const Text(
                            'تحديد الكل',
                            style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Quotes list
        Expanded(
          child: _isLoading
              ? const LoadingWidget()
              : Consumer<QuoteProvider>(
                  builder: (context, quoteProvider, child) {
                    if (quoteProvider.quotes.isEmpty) {
                      return EmptyStateWidget(
                        icon: Icons.description_outlined,
                        title: 'لا توجد عروض',
                        subtitle: _selectedStatus == 'all'
                            ? 'لم يتم إنشاء أي عروض بعد'
                            : 'لا توجد عروض في حالة $_selectedStatus',
                        actionText: 'إنشاء عرض جديد',
                        onActionPressed: _navigateToCreateQuote,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refreshQuotes,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: quoteProvider.quotes.length,
                        itemBuilder: (context, index) {
                          final quote = quoteProvider.quotes[index];
                          final isSelected = quoteProvider.selectedQuoteIds
                              .contains(quote.id);

                          return QuoteCard(
                            quote: quote,
                            isSelected: isSelected,
                            onTap: () => _navigateToQuoteDetail(quote),
                            onDelete: () => _deleteQuote(quote.id),
                            onDuplicate: () => _duplicateQuote(quote),
                            onShare: () {
                              SnackBarUtils.showInfo(
                                context,
                                'ميزة المشاركة قريباً',
                              );
                            },
                            onStatusChanged: _refreshQuotes,
                            onSelectionChanged: (selected) {
                              quoteProvider.toggleQuoteSelection(quote.id);
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// Build sorting dropdown
  Widget _buildSortingDropdown(QuoteProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.sort, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButton<String>(
              value: provider.sortBy,
              isExpanded: true,
              underline: Container(),
              items: [
                DropdownMenuItem(
                  value: 'createdAt',
                  child: Row(
                    children: [
                      const Icon(Icons.schedule, size: 18),
                      const SizedBox(width: 8),
                      const Text('التاريخ'),
                      const SizedBox(width: 4),
                      Icon(
                        provider.sortDescending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        size: 14,
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'totalAmount',
                  child: Row(
                    children: [
                      const Icon(Icons.monetization_on, size: 18),
                      const SizedBox(width: 8),
                      const Text('المبلغ'),
                      const SizedBox(width: 4),
                      Icon(
                        provider.sortDescending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        size: 14,
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'status',
                  child: Row(
                    children: [
                      const Icon(Icons.label, size: 18),
                      const SizedBox(width: 8),
                      const Text('الحالة'),
                      const SizedBox(width: 4),
                      Icon(
                        provider.sortDescending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  provider.setSorting(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build stats tab
  Widget _buildStatsTab(QuoteProvider provider) {
    return Consumer<QuoteProvider>(
      builder: (context, quoteProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick stats
              _buildQuickStats(quoteProvider),
              const SizedBox(height: 24),

              // Status distribution
              _buildStatusChart(quoteProvider),
              const SizedBox(height: 24),

              // Top customers
              _buildTopCustomers(quoteProvider),
              const SizedBox(height: 24),

              // Quote trends
              _buildQuoteTrends(quoteProvider),
            ],
          ),
        );
      },
    );
  }

  /// Build quick stats card
  Widget _buildQuickStats(QuoteProvider quoteProvider) {
    final stats = quoteProvider.quoteStats;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إحصائيات سريعة',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'إجمالي العروض',
                    (stats['totalQuotes'] ?? 0).toString(),
                    Icons.description,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'المعتمدة',
                    (stats['approvedQuotes'] ?? 0).toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'المرسلة',
                    (stats['sentQuotes'] ?? 0).toString(),
                    Icons.send,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'المرفوضة',
                    (stats['rejectedQuotes'] ?? 0).toString(),
                    Icons.cancel,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'إجمالي القيمة',
                    CurrencyFormatter.formatSAR(
                      (stats['totalValue'] ?? 0).toDouble(),
                    ),
                    Icons.monetization_on,
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'المنتهية الصلاحية',
                    (stats['expiredQuotes'] ?? 0).toString(),
                    Icons.schedule,
                    Colors.amber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build individual stat card
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Build status distribution chart
  Widget _buildStatusChart(QuoteProvider quoteProvider) {
    final stats = quoteProvider.quoteStats;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع العروض حسب الحالة',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            Column(
              children: [
                _buildStatusBar(
                  'مسودة',
                  stats['draftQuotes'] ?? 0,
                  Colors.grey,
                ),
                const SizedBox(height: 12),
                _buildStatusBar('مرسل', stats['sentQuotes'] ?? 0, Colors.blue),
                const SizedBox(height: 12),
                _buildStatusBar(
                  'معتمد',
                  stats['approvedQuotes'] ?? 0,
                  Colors.green,
                ),
                const SizedBox(height: 12),
                _buildStatusBar(
                  'مرفوض',
                  stats['rejectedQuotes'] ?? 0,
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build individual status bar
  Widget _buildStatusBar(String label, int count, Color color) {
    final total = Provider.of<QuoteProvider>(context).allQuotes.length;
    final percentage = total > 0 ? (count / total) * 100 : 0;

    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            '$count (${percentage.toStringAsFixed(0)}%)',
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  /// Build top customers section
  Widget _buildTopCustomers(QuoteProvider quoteProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('أفضل العملاء', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),

            SizedBox(
              height: 200,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.show_chart, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'الرسم البياني قيد التطوير',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build quote trends section
  Widget _buildQuoteTrends(QuoteProvider quoteProvider) {
    final stats = quoteProvider.quoteStats;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اتجاهات العروض',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildTrendCard(
                    'معدل القبول',
                    _calculateAcceptanceRate(stats),
                    Icons.trending_up,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTrendCard(
                    'متوسط القيمة',
                    _calculateAverageValue(stats),
                    Icons.monetization_on,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildTrendCard(
                    'إجمالي العروض',
                    '${stats['totalQuotes'] ?? 0}',
                    Icons.description,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTrendCard(
                    'القيمة الإجمالية',
                    CurrencyFormatter.formatSAR(
                      (stats['totalValue'] ?? 0).toDouble(),
                    ),
                    Icons.account_balance,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Calculate acceptance rate
  String _calculateAcceptanceRate(Map<String, dynamic> stats) {
    final total = stats['totalQuotes'] as int? ?? 0;
    final approved = stats['approvedQuotes'] as int? ?? 0;

    if (total == 0) return '0%';
    final percentage = ((approved / total) * 100).toStringAsFixed(1);
    return '$percentage%';
  }

  /// Calculate average quote value
  String _calculateAverageValue(Map<String, dynamic> stats) {
    final total = stats['totalQuotes'] as int? ?? 0;
    final totalValue = stats['totalValue'] as double? ?? 0.0;

    if (total == 0) return '0 ر.س';
    final average = totalValue / total;
    return CurrencyFormatter.formatSAR(average);
  }

  /// Build trend card
  Widget _buildTrendCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
