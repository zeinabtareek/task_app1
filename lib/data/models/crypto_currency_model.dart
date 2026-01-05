import '../../domain/entities/crypto_currency.dart';

class CryptoCurrencyModel extends CryptoCurrency {
  const CryptoCurrencyModel({
    required super.uuid,
    required super.symbol,
    required super.name,
    super.color,
    super.iconUrl,
    super.marketCap,
    required super.price,
    required super.rank,
    super.listedAt,
    required super.change,
    required super.btcPrice,
    super.sparkline,
    super.lowVolume,
    super.tier,
    super.coinrankingUrl,
    super.volume24h,
    super.supply,
    super.description,
    super.websiteUrl,
    this.high24h,
    this.low24h,
  });

  @override
  final String? high24h;
  
  @override
  final String? low24h;

  factory CryptoCurrencyModel.fromJson(Map<String, dynamic> json) {
    return CryptoCurrencyModel(
      uuid: json['uuid'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      color: json['color'] as String?,
      iconUrl: json['iconUrl'] as String?,
      marketCap: json['marketCap'] as String?,
      price: json['price'] as String,
      rank: json['rank'] as int,
      listedAt: json['listedAt'] as int?,
      change: json['change'] as String,
      btcPrice: json['btcPrice'] as String,
      sparkline: json['sparkline'] != null
          ? List<String>.from(json['sparkline'] as List)
          : null,
      lowVolume: json['lowVolume'] as bool?,
      tier: json['tier'] as int?,
      coinrankingUrl: json['coinrankingUrl'] as String?,
      volume24h: json['24hVolume'] as String?,
      supply: json['supply'] != null
          ? CryptoSupplyModel.fromJson(json['supply'] as Map<String, dynamic>)
          : null,
      description: json['description'] as String?,
      websiteUrl: json['websiteUrl'] as String?,
      high24h: json['high24h'] as String?,
      low24h: json['low24h'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'symbol': symbol,
      'name': name,
      'color': color,
      'iconUrl': iconUrl,
      'marketCap': marketCap,
      'price': price,
      'rank': rank,
      'listedAt': listedAt,
      'change': change,
      'btcPrice': btcPrice,
      'sparkline': sparkline,
      'lowVolume': lowVolume,
      'tier': tier,
      'coinrankingUrl': coinrankingUrl,
      '24hVolume': volume24h,
      'supply': supply != null
          ? (supply as CryptoSupplyModel).toJson()
          : null,
      'description': description,
      'websiteUrl': websiteUrl,
      'high24h': high24h,
      'low24h': low24h,
    };
  }

  CryptoCurrency toEntity() {
    return CryptoCurrency(
      uuid: uuid,
      symbol: symbol,
      name: name,
      color: color,
      iconUrl: iconUrl,
      marketCap: marketCap,
      price: price,
      rank: rank,
      listedAt: listedAt,
      change: change,
      btcPrice: btcPrice,
      sparkline: sparkline,
      lowVolume: lowVolume,
      tier: tier,
      coinrankingUrl: coinrankingUrl,
      volume24h: volume24h,
      supply: supply,
      description: description,
      websiteUrl: websiteUrl,
    );
  }
}

class CryptoSupplyModel extends CryptoSupply {
  const CryptoSupplyModel({
    required super.circulating,
    required super.confirmed,
    super.max,
    super.total,
  });

  factory CryptoSupplyModel.fromJson(Map<String, dynamic> json) {
    return CryptoSupplyModel(
      circulating: json['circulating']?.toString() ?? '',
      confirmed: json['confirmed']?.toString() ?? '',
      max: json['max']?.toString(),
      total: json['total']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'circulating': circulating,
      'confirmed': confirmed,
      'max': max,
      'total': total,
    };
  }
}
