import 'dart:convert';
import 'package:http/http.dart' as http;

const apiBase = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8000');

class Api {
  static Future<Map<String,String>> headers({bool jsonBody=false}) async {
    return {'Accept':'application/json', if(jsonBody) 'Content-Type':'application/json'};
  }
  static Future<dynamic> request(String method, String path, {Map<String,dynamic>? body, Map<String,String>? query}) async {
    final uri = Uri.parse('$apiBase$path').replace(queryParameters: query);
    final h = await headers(jsonBody: body != null);
    late http.Response r;
    switch(method) {
      case 'GET': r=await http.get(uri,headers:h); break;
      case 'POST': r=await http.post(uri,headers:h,body:jsonEncode(body)); break;
      case 'PATCH': r=await http.patch(uri,headers:h,body:jsonEncode(body)); break;
      case 'DELETE': r=await http.delete(uri,headers:h); break;
      default: throw Exception('Unsupported request');
    }
    final data = r.body.isEmpty ? {} : jsonDecode(r.body);
    if(r.statusCode < 200 || r.statusCode >= 300) throw Exception(data is Map ? (data['detail'] ?? 'Request failed').toString() : 'Request failed');
    return data;
  }
}
