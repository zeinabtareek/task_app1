import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/favorites_provider.dart';
import '../../domain/entities/crypto_currency.dart';

class CryptoItem extends ConsumerStatefulWidget {
  final CryptoCurrency crypto;
  final VoidCallback onTap;

  const CryptoItem({
    super.key,
    required this.crypto,
    required this.onTap,
  });

  @override
  ConsumerState<CryptoItem> createState() => _CryptoItemState();
}

class _CryptoItemState extends ConsumerState<CryptoItem> {
  Future<void> _toggleFavorite() async {
    await ref.read(favoritesProvider.notifier).toggleFavorite(widget.crypto.uuid);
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

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFavorite = favoritesAsync.value?.contains(widget.crypto.uuid) ?? false;

    return InkWell(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[800],
              ),
              child: widget.crypto.iconUrl != null
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: widget.crypto.iconUrl!,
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
                    widget.crypto.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.crypto.symbol} • Rank #${widget.crypto.rank}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${_formatPrice(widget.crypto.price)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      double.parse(widget.crypto.change) > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: _getChangeColor(widget.crypto.change),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${double.parse(widget.crypto.change).abs().toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 13,
                        color: _getChangeColor(widget.crypto.change),
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _toggleFavorite,
              child: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.grey[600],
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
