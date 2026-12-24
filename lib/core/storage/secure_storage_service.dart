import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _flutterSecureStorage;
  const SecureStorageService({required this._flutterSecureStorage});
  static const String _tokenKey = 'driver_access_token';

  Future<void> saveDriverToke(String token) async {
    await _flutterSecureStorage.write(key: _tokenKey, value: token);
  }
  Future<String?> getDriverToken()async{
    return await _flutterSecureStorage.read(key: _tokenKey);
  }

  Future<void> deleteDriverToken() async {
    await _flutterSecureStorage.delete(key: _tokenKey);
  }
}