import 'package:equatable/equatable.dart';
import 'crypto_currency.dart';

class CryptoDetail extends Equatable {
  const CryptoDetail({
    required this.currency,
    required this.high24h,
    required this.low24h,
    this.history,
  });

  final CryptoCurrency currency;
  final String high24h;
  final String low24h;
  final List<PriceHistory>? history;

  @override
  List<Object?> get props => [currency, high24h, low24h, history];
}

class PriceHistory extends Equatable {
  const PriceHistory({
    required this.price,
    required this.timestamp,
  });

  final double price;
  final int timestamp;

  @override
  List<Object?> get props => [price, timestamp];
}
