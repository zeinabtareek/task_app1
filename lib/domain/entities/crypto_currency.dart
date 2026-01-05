import 'package:equatable/equatable.dart';

class CryptoCurrency extends Equatable {
  const CryptoCurrency({
    required this.uuid,
    required this.symbol,
    required this.name,
    required this.color,
    required this.iconUrl,
    required this.marketCap,
    required this.price,
    required this.rank,
    required this.listedAt,
    required this.change,
    required this.btcPrice,
    this.sparkline,
    this.lowVolume,
    this.tier,
    this.coinrankingUrl,
    this.volume24h,
    this.supply,
    this.description,
    this.websiteUrl,
  });

  final String uuid;
  final String symbol;
  final String name;
  final String? color;
  final String? iconUrl;
  final String? marketCap;
  final String price;
  final int rank;
  final int? listedAt;
  final String change;
  final String btcPrice;
  final List<String>? sparkline;
  final bool? lowVolume;
  final int? tier;
  final String? coinrankingUrl;
  final String? volume24h;
  final CryptoSupply? supply;
  final String? description;
  final String? websiteUrl;
  
  String? get high24h => null;
  String? get low24h => null;

  @override
  List<Object?> get props => [
        uuid,
        symbol,
        name,
        color,
        iconUrl,
        marketCap,
        price,
        rank,
        listedAt,
        change,
        btcPrice,
        sparkline,
        lowVolume,
        tier,
        coinrankingUrl,
        volume24h,
        supply,
        description,
        websiteUrl,
      ];

  CryptoCurrency copyWith({
    String? uuid,
    String? symbol,
    String? name,
    String? color,
    String? iconUrl,
    String? marketCap,
    String? price,
    int? rank,
    int? listedAt,
    String? change,
    String? btcPrice,
    List<String>? sparkline,
    bool? lowVolume,
    int? tier,
    String? coinrankingUrl,
    String? volume24h,
    CryptoSupply? supply,
    String? description,
    String? websiteUrl,
    String? high24h,
    String? low24h,
  }) {
    return CryptoCurrency(
      uuid: uuid ?? this.uuid,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      color: color ?? this.color,
      iconUrl: iconUrl ?? this.iconUrl,
      marketCap: marketCap ?? this.marketCap,
      price: price ?? this.price,
      rank: rank ?? this.rank,
      listedAt: listedAt ?? this.listedAt,
      change: change ?? this.change,
      btcPrice: btcPrice ?? this.btcPrice,
      sparkline: sparkline ?? this.sparkline,
      lowVolume: lowVolume ?? this.lowVolume,
      tier: tier ?? this.tier,
      coinrankingUrl: coinrankingUrl ?? this.coinrankingUrl,
      volume24h: volume24h ?? this.volume24h,
      supply: supply ?? this.supply,
      description: description ?? this.description,
      websiteUrl: websiteUrl ?? this.websiteUrl,
    );
  }
}

class CryptoSupply extends Equatable {
  const CryptoSupply({
    required this.circulating,
    required this.confirmed,
    required this.max,
    required this.total,
  });

  final String circulating;
  final String confirmed;
  final String? max;
  final String? total;

  @override
  List<Object?> get props => [circulating, confirmed, max, total];
}
