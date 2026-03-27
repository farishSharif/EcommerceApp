import 'package:dio/dio.dart';
import 'package:e_commerce_app_supabase/core/sensitive_data.dart';

class ApiServices {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "$supabaseUrl/rest/v1/",
      headers: {"apiKey": anonKey},
    ),
  );

  // GET: fetch data from endpoint (path is relative path to baseUrl).
  Future<Response> getData(String path) async {
    return await _dio.get(path);
  }

  // POST: send data to create a new resource on server (path is endpoint, data is JSON body).
  Future<Response> postData(String path, Map<String, dynamic> data) async {
    return await _dio.post(path, data: data);
  }

  // PATCH: update part of a resource (usually using filter/id in path).
  Future<Response> patchData(String path, Map<String, dynamic> data) async {
    return await _dio.patch(path, data: data);
  }

  // DELETE: delete resource (usually using filter/id in path).
  Future<Response> deleteData(String path) async {
    return await _dio.delete(path);
  }
}
