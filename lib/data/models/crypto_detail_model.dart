import '../../domain/entities/crypto_detail.dart';
import '../../domain/entities/crypto_currency.dart';
import 'crypto_currency_model.dart';

class CryptoDetailModel extends CryptoDetail {
  const CryptoDetailModel({
    required super.currency,
    required super.high24h,
    required super.low24h,
    super.history,
  });

  factory CryptoDetailModel.fromJson(Map<String, dynamic> json) {
    final currencyData = json['coin'] as Map<String, dynamic>? ?? json;
    final currency = CryptoCurrencyModel.fromJson(currencyData);
    
    return CryptoDetailModel(
      currency: currency.toEntity(),
      high24h: json['high24h']?.toString() ?? currency.high24h ?? '0',
      low24h: json['low24h']?.toString() ?? currency.low24h ?? '0',
      history: json['history'] != null
          ? (json['history'] as List)
              .map((e) => PriceHistoryModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }
}

class PriceHistoryModel extends PriceHistory {
  const PriceHistoryModel({
    required super.price,
    required super.timestamp,
  });

  factory PriceHistoryModel.fromJson(Map<String, dynamic> json) {
    return PriceHistoryModel(
      price: (json['price'] as num).toDouble(),
      timestamp: json['timestamp'] as int,
    );
  }
}
