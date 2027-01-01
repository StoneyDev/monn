import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'steam_api.g.dart';

@RestApi(baseUrl: 'https://steamcommunity.com/')
abstract class SteamApi {
  factory SteamApi(Dio dio) = _SteamApi;

  @GET('id/{username}/?xml=1')
  @DioResponseType(ResponseType.plain)
  Future<String> getProfile(@Path() String username);

  @GET('inventory/{steamId}/730/2?l=english&count=1000')
  @DioResponseType(ResponseType.plain)
  Future<String> getInventory(@Path() String steamId);
}
