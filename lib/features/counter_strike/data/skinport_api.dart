import 'package:dio/dio.dart';
import 'package:monn/features/counter_strike/domain/skinport_sales.dart';
import 'package:retrofit/retrofit.dart';

part 'skinport_api.g.dart';

@RestApi(baseUrl: 'https://api.skinport.com/')
abstract class SkinportApi {
  factory SkinportApi(Dio dio) = _SkinportApi;

  @GET('/v1/sales/history?app_id=730&currency=EUR')
  Future<List<SkinportSales>> getSalesHistory(
    @Query('market_hash_name') String marketHashNames,
  );

  /// Every item of the market, in Brotli: 1.6 MB, and 16 MB once decoded.
  @GET('/v1/items?app_id=730&currency=EUR')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> getItems();
}
