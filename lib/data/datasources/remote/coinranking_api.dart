import 'package:dio/dio.dart';
import '../../../domain/entities/crypto_detail.dart';
import 'api_calls.dart';

class CoinRankingApi {
  final ApiCalls _apiCalls;

  CoinRankingApi(Dio dio) : _apiCalls = ApiCalls(dio);

  Future<Map<String, dynamic>> getCoins({
    int offset = 0,
    int limit = 20,
    String? orderBy,
    String? orderDirection,
  }) async {
    return _apiCalls.getCoins(
      offset: offset,
      limit: limit,
      orderBy: orderBy,
      orderDirection: orderDirection,
    );
  }

  Future<dynamic> getCoinDetail(String uuid) async {
    return _apiCalls.getCoinDetail(uuid);
  }

  Future<List<PriceHistory>> getCoinHistory(
    String uuid, {
    String timePeriod = '24h',
  }) async {
    return _apiCalls.getCoinHistory(uuid, timePeriod: timePeriod);
  }

  Future<Map<String, dynamic>> getCoinPrice(
    String uuid, {
    String? referenceCurrencyUuid,
    int? timestamp,
  }) async {
    return _apiCalls.getCoinPrice(
      uuid,
      referenceCurrencyUuid: referenceCurrencyUuid,
      timestamp: timestamp,
    );
  }

  Future<Map<String, dynamic>> getCoinStats({
    String? referenceCurrencyUuid,
    String timePeriod = '24h',
    List<String>? uuids,
    String? tags,
  }) async {
    return _apiCalls.getCoinStats(
      referenceCurrencyUuid: referenceCurrencyUuid,
      timePeriod: timePeriod,
      uuids: uuids,
      tags: tags,
    );
  }

  Future<Map<String, dynamic>> getCoinPriceHistory(
    String uuid, {
    String timePeriod = '24h',
    String? referenceCurrencyUuid,
  }) async {
    return _apiCalls.getCoinPriceHistory(
      uuid,
      timePeriod: timePeriod,
      referenceCurrencyUuid: referenceCurrencyUuid,
    );
  }

  Future<Map<String, dynamic>> getTags({
    String? referenceCurrencyUuid,
    String timePeriod = '24h',
    String? type,
    int? limit,
    int? offset,
    String? cursor,
  }) async {
    return _apiCalls.getTags(
      referenceCurrencyUuid: referenceCurrencyUuid,
      timePeriod: timePeriod,
      type: type,
      limit: limit,
      offset: offset,
      cursor: cursor,
    );
  }

  Future<Map<String, dynamic>> getTagDetails(
    String slug, {
    String? referenceCurrencyUuid,
    String timePeriod = '24h',
  }) async {
    return _apiCalls.getTagDetails(
      slug,
      referenceCurrencyUuid: referenceCurrencyUuid,
      timePeriod: timePeriod,
    );
  }
}
