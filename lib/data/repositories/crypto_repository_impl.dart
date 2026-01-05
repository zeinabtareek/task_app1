import 'dart:developer' as developer;
import '../../domain/entities/crypto_currency.dart';
import '../../domain/entities/crypto_detail.dart';
import '../datasources/remote/coinranking_api.dart';
import '../models/crypto_currency_model.dart';
import '../models/crypto_detail_model.dart';

class CryptoRepositoryImpl {
  final CoinRankingApi _api;

  CryptoRepositoryImpl(this._api);

  Future<({List<CryptoCurrency> coins, int total})> getCoins({
    int offset = 0,
    int limit = 20,
    String? orderBy,
    String? orderDirection,
  }) async {
    developer.log(
      '📦 [REPOSITORY] getCoins called - offset: $offset, limit: $limit',
      name: 'REPOSITORY',
    );

    try {
      final response = await _api.getCoins(
        offset: offset,
        limit: limit,
        orderBy: orderBy,
        orderDirection: orderDirection,
      );

      developer.log(
        '📦 [REPOSITORY] getCoins response received',
        name: 'REPOSITORY',
      );

      final data = response['data'] as Map<String, dynamic>;
      final coinsList = data['coins'] as List;
      final total = data['stats']?['total'] as int? ?? 0;

      developer.log(
        '📦 [REPOSITORY] Parsing ${coinsList.length} coins, total available: $total',
        name: 'REPOSITORY',
      );

      final coins = coinsList
          .map((coin) =>
              CryptoCurrencyModel.fromJson(coin as Map<String, dynamic>))
          .map((model) => model.toEntity())
          .toList();

      developer.log(
        '✅ [REPOSITORY] getCoins completed successfully',
        name: 'REPOSITORY',
      );

      return (coins: coins, total: total);
    } catch (e) {
      developer.log(
        '❌ [REPOSITORY] getCoins failed: ${e.toString()}',
        name: 'REPOSITORY',
        error: e,
      );
      rethrow;
    }
  }

  Future<CryptoDetail> getCoinDetail(String uuid) async {
    developer.log(
      '📦 [REPOSITORY] getCoinDetail called - UUID: $uuid',
      name: 'REPOSITORY',
    );

    try {
      final detail = await _api.getCoinDetail(uuid);
      
      developer.log(
        '📦 [REPOSITORY] Coin detail received, fetching history...',
        name: 'REPOSITORY',
      );

      List<PriceHistory> history = [];
      try {
        history = await _api.getCoinHistory(uuid, timePeriod: '24h');
        developer.log(
          '📦 [REPOSITORY] History fetched: ${history.length} entries',
          name: 'REPOSITORY',
        );
      } catch (e) {
        developer.log(
          '⚠️ [REPOSITORY] History fetch failed (non-critical): ${e.toString()}',
          name: 'REPOSITORY',
        );
      }

      final cryptoDetail = CryptoDetail(
        currency: detail.currency,
        high24h: detail.high24h,
        low24h: detail.low24h,
        history: history.isNotEmpty ? history : null,
      );

      developer.log(
        '✅ [REPOSITORY] getCoinDetail completed successfully',
        name: 'REPOSITORY',
      );

      return cryptoDetail;
    } catch (e) {
      developer.log(
        '❌ [REPOSITORY] getCoinDetail failed: ${e.toString()}',
        name: 'REPOSITORY',
        error: e,
      );
      rethrow;
    }
  }
}
