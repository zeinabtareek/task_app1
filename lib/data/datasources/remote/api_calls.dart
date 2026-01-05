import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import '../../../core/config/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/error_handler.dart';
import '../../../domain/entities/crypto_detail.dart';
import '../../models/crypto_currency_model.dart';
import '../../models/crypto_detail_model.dart';

printLog(String message, {String? name, dynamic error}) {
  if (name != null) {
    print('[$name] $message');
  } else {
    print(message);
  }
  if (error != null) {
    developer.log(message, name: name ?? 'API_CALLS', error: error);
  } else {
    developer.log(message, name: name ?? 'API_CALLS');
  }
}

class ApiCalls {
  final Dio _dio;

  ApiCalls(this._dio) {
    _dio.options.baseUrl = Env.coinrankingBaseUrl;
    _dio.options.headers = {
      'x-access-token': Env.coinrankingApiKey,
    };
    
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      logPrint: (object) {
        print('📡 [API] $object');
      },
    ));
  }

  Future<Map<String, dynamic>> getCoins({
    int offset = 0,
    int limit = 20,
    String? orderBy,
    String? orderDirection,
  }) async {
    const endpoint = '/coins';
      print('🔄 [GET_COINS] Starting request - offset: $offset, limit: $limit, orderBy: $orderBy, orderDirection: $orderDirection');

    try {
      final queryParams = <String, dynamic>{
        'offset': offset,
        'limit': limit,
      };

      if (orderBy != null) {
        queryParams['orderBy'] = orderBy;
      }

      if (orderDirection != null) {
        queryParams['orderDirection'] = orderDirection;
      }

      print('📤 [GET_COINS] Sending request to: $endpoint with params: $queryParams');

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
      );
      stopwatch.stop();

      developer.log(
        '✅ [GET_COINS] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms',
        name: 'API_CALLS',
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final coinsCount = (data['data']?['coins'] as List?)?.length ?? 0;
        developer.log(
          '📊 [GET_COINS] Received $coinsCount coins',
          name: 'API_CALLS',
        );
        return data;
      } else {
        developer.log(
          '❌ [GET_COINS] Failed - Status: ${response.statusCode}',
          name: 'API_CALLS',
        );
        throw ServerFailure('Failed to fetch coins: ${response.statusCode}');
      }
    } catch (e) {
      developer.log(
        '❌ [GET_COINS] Error: ${e.toString()}',
        name: 'API_CALLS',
        error: e,
      );

      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          developer.log(
            '🌐 [GET_COINS] Network error detected',
            name: 'API_CALLS',
          );
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        developer.log(
          '🔴 [GET_COINS] Server error: ${e.message}',
          name: 'API_CALLS',
        );
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }

  Future<CryptoDetailModel> getCoinDetail(String uuid) async {
    final endpoint = '/coin/$uuid';
    developer.log(
      '🔄 [GET_COIN_DETAIL] Starting request - UUID: $uuid',
      name: 'API_CALLS',
    );

    try {
      developer.log(
        '📤 [GET_COIN_DETAIL] Sending request to: $endpoint',
        name: 'API_CALLS',
      );

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(endpoint);
      stopwatch.stop();

      developer.log(
        '✅ [GET_COIN_DETAIL] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms',
        name: 'API_CALLS',
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final coinData = data['data']?['coin'] as Map<String, dynamic>?;
        
        if (coinData != null) {
          developer.log(
            '📊 [GET_COIN_DETAIL] Parsing coin data for: ${coinData['name'] ?? 'Unknown'}',
            name: 'API_CALLS',
          );
          return CryptoDetailModel.fromJson(coinData);
        }
        
        developer.log(
          '❌ [GET_COIN_DETAIL] Coin data not found in response',
          name: 'API_CALLS',
        );
        throw ServerFailure('Coin data not found in response');
      } else {
        developer.log(
          '❌ [GET_COIN_DETAIL] Failed - Status: ${response.statusCode}',
          name: 'API_CALLS',
        );
        throw ServerFailure('Failed to fetch coin detail: ${response.statusCode}');
      }
    } catch (e) {
      developer.log(
        '❌ [GET_COIN_DETAIL] Error: ${e.toString()}',
        name: 'API_CALLS',
        error: e,
      );

      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          developer.log(
            '🌐 [GET_COIN_DETAIL] Network error detected',
            name: 'API_CALLS',
          );
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        developer.log(
          '🔴 [GET_COIN_DETAIL] Server error: ${e.message}',
          name: 'API_CALLS',
        );
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }

  Future<List<PriceHistory>> getCoinHistory(
    String uuid, {
    String timePeriod = '24h',
  }) async {
    final endpoint = '/coin/$uuid/history';
    developer.log(
      '🔄 [GET_COIN_HISTORY] Starting request - UUID: $uuid, TimePeriod: $timePeriod',
      name: 'API_CALLS',
    );

    try {
      developer.log(
        '📤 [GET_COIN_HISTORY] Sending request to: $endpoint with params: {timePeriod: $timePeriod}',
        name: 'API_CALLS',
      );

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(
        endpoint,
        queryParameters: {'timePeriod': timePeriod},
      );
      stopwatch.stop();

      developer.log(
        '✅ [GET_COIN_HISTORY] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms',
        name: 'API_CALLS',
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final history = data['data']?['history'] as List?;
        
        if (history != null && history.isNotEmpty) {
          final historyList = history
              .map((e) => PriceHistoryModel.fromJson(e as Map<String, dynamic>))
              .toList();
          developer.log(
            '📊 [GET_COIN_HISTORY] Received ${historyList.length} history entries',
            name: 'API_CALLS',
          );
          return historyList;
        }
        
        developer.log(
          '⚠️ [GET_COIN_HISTORY] No history data available, returning empty list',
          name: 'API_CALLS',
        );
        return [];
      } else {
        developer.log(
          '❌ [GET_COIN_HISTORY] Failed - Status: ${response.statusCode}',
          name: 'API_CALLS',
        );
        throw ServerFailure('Failed to fetch coin history: ${response.statusCode}');
      }
    } catch (e) {
      developer.log(
        '❌ [GET_COIN_HISTORY] Error: ${e.toString()}',
        name: 'API_CALLS',
        error: e,
      );

      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          developer.log(
            '🌐 [GET_COIN_HISTORY] Network error detected',
            name: 'API_CALLS',
          );
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        
        if (e.response?.statusCode == 404) {
          developer.log(
            '⚠️ [GET_COIN_HISTORY] 404 Not Found - History not available, returning empty list',
            name: 'API_CALLS',
          );
          return [];
        }
        
        developer.log(
          '🔴 [GET_COIN_HISTORY] Server error: ${e.message} - Returning empty list (non-critical)',
          name: 'API_CALLS',
        );
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      
      developer.log(
        '⚠️ [GET_COIN_HISTORY] Unknown error, returning empty list (non-critical)',
        name: 'API_CALLS',
      );
      return [];
    }
  }

  Future<Map<String, dynamic>> getCoinPrice(
    String uuid, {
    String? referenceCurrencyUuid,
    int? timestamp,
  }) async {
    final endpoint = '/coin/$uuid/price';
    print('🔄 [GET_COIN_PRICE] Starting request - UUID: $uuid, timestamp: $timestamp');

    try {
      final queryParams = <String, dynamic>{};
      if (referenceCurrencyUuid != null) {
        queryParams['referenceCurrencyUuid'] = referenceCurrencyUuid;
      }
      if (timestamp != null) {
        queryParams['timestamp'] = timestamp;
      }

      print('📤 [GET_COIN_PRICE] Sending request to: $endpoint with params: $queryParams');

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      stopwatch.stop();

      print('✅ [GET_COIN_PRICE] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        print('📊 [GET_COIN_PRICE] Received price data');
        return data;
      } else {
        print('❌ [GET_COIN_PRICE] Failed - Status: ${response.statusCode}');
        throw ServerFailure('Failed to fetch coin price: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [GET_COIN_PRICE] Error: ${e.toString()}');
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }

  Future<Map<String, dynamic>> getCoinStats({
    String? referenceCurrencyUuid,
    String timePeriod = '24h',
    List<String>? uuids,
    String? tags,
  }) async {
    const endpoint = '/stats/coins';
    print('🔄 [GET_COIN_STATS] Starting request - timePeriod: $timePeriod');

    try {
      final queryParams = <String, dynamic>{
        'timePeriod': timePeriod,
      };
      if (referenceCurrencyUuid != null) {
        queryParams['referenceCurrencyUuid'] = referenceCurrencyUuid;
      }
      if (uuids != null && uuids.isNotEmpty) {
        queryParams['uuids'] = uuids;
      }
      if (tags != null) {
        queryParams['tags'] = tags;
      }

      print('📤 [GET_COIN_STATS] Sending request to: $endpoint with params: $queryParams');

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      stopwatch.stop();

      print('✅ [GET_COIN_STATS] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        print('📊 [GET_COIN_STATS] Received stats data');
        return data;
      } else {
        print('❌ [GET_COIN_STATS] Failed - Status: ${response.statusCode}');
        throw ServerFailure('Failed to fetch coin stats: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [GET_COIN_STATS] Error: ${e.toString()}');
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }

  Future<Map<String, dynamic>> getCoinPriceHistory(
    String uuid, {
    String timePeriod = '24h',
    String? referenceCurrencyUuid,
  }) async {
    final endpoint = '/coin/$uuid/price-history';
    print('🔄 [GET_COIN_PRICE_HISTORY] Starting request - UUID: $uuid, timePeriod: $timePeriod');

    try {
      final queryParams = <String, dynamic>{
        'timePeriod': timePeriod,
      };
      if (referenceCurrencyUuid != null) {
        queryParams['referenceCurrencyUuid'] = referenceCurrencyUuid;
      }

      print('📤 [GET_COIN_PRICE_HISTORY] Sending request to: $endpoint with params: $queryParams');

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      stopwatch.stop();

      print('✅ [GET_COIN_PRICE_HISTORY] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final history = data['data']?['history'] as List?;
        print('📊 [GET_COIN_PRICE_HISTORY] Received ${history?.length ?? 0} history entries');
        return data;
      } else {
        print('❌ [GET_COIN_PRICE_HISTORY] Failed - Status: ${response.statusCode}');
        throw ServerFailure('Failed to fetch coin price history: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [GET_COIN_PRICE_HISTORY] Error: ${e.toString()}');
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }

  Future<Map<String, dynamic>> getTags({
    String? referenceCurrencyUuid,
    String timePeriod = '24h',
    String? type,
    int? limit,
    int? offset,
    String? cursor,
  }) async {
    const endpoint = '/tags';
    print('🔄 [GET_TAGS] Starting request - timePeriod: $timePeriod, type: $type');

    try {
      final queryParams = <String, dynamic>{
        'timePeriod': timePeriod,
      };
      if (referenceCurrencyUuid != null) {
        queryParams['referenceCurrencyUuid'] = referenceCurrencyUuid;
      }
      if (type != null) {
        queryParams['type'] = type;
      }
      if (limit != null) {
        queryParams['limit'] = limit;
      }
      if (offset != null) {
        queryParams['offset'] = offset;
      }
      if (cursor != null) {
        queryParams['cursor'] = cursor;
      }

      print('📤 [GET_TAGS] Sending request to: $endpoint with params: $queryParams');

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      stopwatch.stop();

      print('✅ [GET_TAGS] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final tags = data['data']?['tags'] as List?;
        print('📊 [GET_TAGS] Received ${tags?.length ?? 0} tags');
        return data;
      } else {
        print('❌ [GET_TAGS] Failed - Status: ${response.statusCode}');
        throw ServerFailure('Failed to fetch tags: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [GET_TAGS] Error: ${e.toString()}');
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }

  Future<Map<String, dynamic>> getTagDetails(
    String slug, {
    String? referenceCurrencyUuid,
    String timePeriod = '24h',
  }) async {
    final endpoint = '/tag/$slug';
    print('🔄 [GET_TAG_DETAILS] Starting request - slug: $slug, timePeriod: $timePeriod');

    try {
      final queryParams = <String, dynamic>{
        'timePeriod': timePeriod,
      };
      if (referenceCurrencyUuid != null) {
        queryParams['referenceCurrencyUuid'] = referenceCurrencyUuid;
      }

      print('📤 [GET_TAG_DETAILS] Sending request to: $endpoint with params: $queryParams');

      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(endpoint, queryParameters: queryParams);
      stopwatch.stop();

      print('✅ [GET_TAG_DETAILS] Success - Status: ${response.statusCode}, Time: ${stopwatch.elapsedMilliseconds}ms');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        print('📊 [GET_TAG_DETAILS] Received tag details');
        return data;
      } else {
        print('❌ [GET_TAG_DETAILS] Failed - Status: ${response.statusCode}');
        throw ServerFailure('Failed to fetch tag details: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [GET_TAG_DETAILS] Error: ${e.toString()}');
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError) {
          throw NetworkFailure(ErrorHandler.getErrorMessage(NetworkFailure()));
        }
        throw ServerFailure(e.message ?? 'Server error occurred');
      }
      throw ErrorHandler.handleException(e);
    }
  }
}
