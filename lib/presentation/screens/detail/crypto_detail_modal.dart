import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/crypto_detail.dart';
import '../../../domain/entities/crypto_currency.dart';
import '../../providers/crypto_provider.dart';
import '../../providers/favorites_provider.dart';

class CryptoDetailModal extends ConsumerWidget {
  final String cryptoId;

  const CryptoDetailModal({super.key, required this.cryptoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(cryptoDetailProvider(cryptoId));
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFavorite = favoritesAsync.value?.contains(cryptoId) ?? false;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1B2E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: detailAsync.when(
            data: (detail) => _buildContent(
              context,
              ref,
              detail,
              scrollController,
              isFavorite,
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error loading details: $error'),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      ref.invalidate(cryptoDetailProvider(cryptoId));
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    CryptoDetail detail,
    ScrollController scrollController,
    bool isFavorite,
  ) {
    final crypto = detail.currency;
    final sparkline = crypto.sparkline ?? [];

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.grey[700],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[800],
              ),
              child: crypto.iconUrl != null
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: crypto.iconUrl!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[800],
                          child: const Icon(Icons.currency_bitcoin, size: 24, color: Colors.white70),
                        ),
                      ),
                    )
                  : const Icon(Icons.currency_bitcoin, size: 24, color: Colors.white70),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    crypto.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    '${crypto.symbol} #${crypto.rank}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                ref.read(favoritesProvider.notifier).toggleFavorite(cryptoId);
              },
              child: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.grey[600],
                size: 28,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          '\$${_formatPrice(crypto.price)}',
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _getChangeColor(crypto.change).withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${double.parse(crypto.change) > 0 ? '+' : ''}${crypto.change}%',
            style: TextStyle(
              color: _getChangeColor(crypto.change),
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 32),
        if (sparkline.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF252640),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Price',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: _buildSparklineChart(sparkline, _getChangeColor(crypto.change)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF252640),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Stats',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),
              _buildStatRow('Rank', '#${crypto.rank}'),
              Divider(height: 24, color: Colors.grey[800]),
              _buildStatRow('Market Cap', _formatMarketCap(crypto.marketCap)),
              Divider(height: 24, color: Colors.grey[800]),
              _buildStatRow('Trading Volume', _formatMarketCap(crypto.volume24h)),
            ],
          ),
        ),
        if (crypto.description != null && crypto.description!.isNotEmpty) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF252640),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What is ${crypto.name}?',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  crypto.description!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[300],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (crypto.websiteUrl != null && crypto.websiteUrl!.isNotEmpty) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF252640),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Website',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                  },
                  child: Text(
                    crypto.websiteUrl!,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[400],
              letterSpacing: -0.2,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSparklineChart(List<String> sparkline, Color color) {
    final prices = sparkline.map((s) => double.tryParse(s) ?? 0.0).where((p) => p > 0).toList();
    if (prices.isEmpty) {
      return const Center(child: Text('No chart data available'));
    }

    final spots = prices
        .asMap()
        .entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
        .toList();

    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final range = maxPrice - minPrice;
    final padding = range * 0.1;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: range > 0 ? range / 4 : null,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[800]!,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2.5,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withOpacity(0.1),
            ),
          ),
        ],
        minX: 0,
        maxX: spots.length > 0 ? spots.length.toDouble() - 1 : 0,
        minY: minPrice - padding,
        maxY: maxPrice + padding,
      ),
    );
  }

  String _formatSupply(String supply, String symbol) {
    try {
      final num = double.parse(supply);
      if (num >= 1e9) {
        return '${(num / 1e9).toStringAsFixed(2)}B $symbol';
      } else if (num >= 1e6) {
        return '${(num / 1e6).toStringAsFixed(2)}M $symbol';
      } else if (num >= 1e3) {
        return '${(num / 1e3).toStringAsFixed(2)}K $symbol';
      } else {
        return '${num.toStringAsFixed(0)} $symbol';
      }
    } catch (e) {
      return '$supply $symbol';
    }
  }

  String _formatPrice(String price) {
    try {
      final numPrice = double.parse(price);
      if (numPrice < 0.01) {
        return numPrice.toStringAsFixed(8);
      } else if (numPrice < 1) {
        return numPrice.toStringAsFixed(4);
      } else {
        return numPrice.toStringAsFixed(2);
      }
    } catch (e) {
      return price;
    }
  }

  String _formatMarketCap(String? marketCap) {
    if (marketCap == null) return 'N/A';
    try {
      final num = double.parse(marketCap);
      if (num >= 1e12) {
        return '\$${(num / 1e12).toStringAsFixed(2)}T';
      } else if (num >= 1e9) {
        return '\$${(num / 1e9).toStringAsFixed(2)}B';
      } else if (num >= 1e6) {
        return '\$${(num / 1e6).toStringAsFixed(2)}M';
      } else {
        return '\$${num.toStringAsFixed(2)}';
      }
    } catch (e) {
      return marketCap;
    }
  }

  Color _getChangeColor(String change) {
    try {
      final changeValue = double.parse(change);
      if (changeValue > 0) {
        return Colors.green;
      } else if (changeValue < 0) {
        return Colors.red;
      }
    } catch (e) {
    }
    return Colors.grey;
  }
}
