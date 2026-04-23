import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../models/auth_models.dart';
import '../../models/common_models.dart';

part 'auth_service.g.dart';

@RestApi()
abstract class AuthService {
  factory AuthService(Dio dio, {String? baseUrl}) = _AuthService;

  @POST('/auth/otp/request')
  Future<OtpRequestResponse> requestOtp(@Body() OtpRequestBody body);

  @POST('/auth/otp/verify')
  Future<OtpVerifyResponse> verifyOtp(@Body() OtpVerifyBody body);

  @POST('/auth/register')
  Future<RegisterResponse> register(@Body() RegisterBody body);

  @POST('/auth/refresh')
  Future<TokenPair> refreshToken(@Body() Map<String, String> body);

  @POST('/auth/logout')
  Future<MessageResponse> logout(@Body() LogoutBody body);
}
