import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/crypto_repository_impl.dart';
import '../../data/datasources/remote/coinranking_api.dart';
import '../../domain/entities/crypto_currency.dart';
import '../../domain/entities/crypto_detail.dart';
import 'package:dio/dio.dart';

enum SortOption {
  price('price'),
  marketCap('marketCap'),
  volume24h('24hVolume'),
  change('change'),
  listedAt('listedAt');

  final String value;
  const SortOption(this.value);
}

enum SortDirection {
  asc('asc'),
  desc('desc');

  final String value;
  const SortDirection(this.value);
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  dio.options.sendTimeout = const Duration(seconds: 30);
  
  dio.interceptors.add(InterceptorsWrapper(
    onError: (error, handler) {
      print('🌐 [DIO] Request error: ${error.message}');
      print('🌐 [DIO] Error type: ${error.type}');
      if (error.response != null) {
        print('🌐 [DIO] Response status: ${error.response?.statusCode}');
        print('🌐 [DIO] Response data: ${error.response?.data}');
      }
      handler.next(error);
    },
  ));
  
  return dio;
});

final coinRankingApiProvider = Provider<CoinRankingApi>((ref) {
  final dio = ref.watch(dioProvider);
  return CoinRankingApi(dio);
});

final cryptoRepositoryProvider = Provider<CryptoRepositoryImpl>((ref) {
  final api = ref.watch(coinRankingApiProvider);
  return CryptoRepositoryImpl(api);
});

final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.marketCap);
final sortDirectionProvider = StateProvider<SortDirection>((ref) => SortDirection.desc);

class CryptoListNotifier extends StateNotifier<AsyncValue<List<CryptoCurrency>>> {
  CryptoListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadCoins();
  }

  final CryptoRepositoryImpl _repository;
  int _currentOffset = 0;
  final int _pageSize = 20;
  bool _hasMore = true;
  SortOption _currentSort = SortOption.marketCap;
  SortDirection _currentDirection = SortDirection.desc;

  Future<void> loadCoins({bool refresh = false}) async {
    if (refresh) {
      _currentOffset = 0;
      _hasMore = true;
      state = const AsyncValue.loading();
    }

    if (!_hasMore && !refresh) return;

    try {
      final result = await _repository.getCoins(
        offset: _currentOffset,
        limit: _pageSize,
        orderBy: _currentSort.value,
        orderDirection: _currentDirection.value,
      );

      final newCoins = result.coins;
      _hasMore = newCoins.length >= _pageSize;

      if (refresh || _currentOffset == 0) {
        state = AsyncValue.data(newCoins);
      } else {
        final currentCoins = state.value ?? [];
        state = AsyncValue.data([...currentCoins, ...newCoins]);
      }

      _currentOffset += _pageSize;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> sortBy(SortOption option, SortDirection direction) async {
    _currentSort = option;
    _currentDirection = direction;
    await loadCoins(refresh: true);
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    await loadCoins();
  }
}

final cryptoListProvider =
    StateNotifierProvider<CryptoListNotifier, AsyncValue<List<CryptoCurrency>>>((ref) {
  final repository = ref.watch(cryptoRepositoryProvider);
  return CryptoListNotifier(repository);
});

final cryptoDetailProvider =
    FutureProvider.family<CryptoDetail, String>((ref, uuid) async {
  final repository = ref.watch(cryptoRepositoryProvider);
  return await repository.getCoinDetail(uuid);
});
