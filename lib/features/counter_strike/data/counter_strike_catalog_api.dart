import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'counter_strike_catalog_api.g.dart';

@RestApi(
  baseUrl:
      'https://raw.githubusercontent.com/ByMykel/CSGO-API/main/public/api/en/',
)
abstract class CounterStrikeCatalogApi {
  factory CounterStrikeCatalogApi(Dio dio) = _CounterStrikeCatalogApi;

  @GET('skins.json')
  @DioResponseType(ResponseType.plain)
  Future<String> getSkins();

  @GET('crates.json')
  @DioResponseType(ResponseType.plain)
  Future<String> getCrates();
}
