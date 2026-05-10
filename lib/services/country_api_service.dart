// lib/services/country_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';
import 'api_exception.dart';

class CountryApiService {
  final String _baseUrl = 'https://restcountries.com/v3.1';
  final Duration _timeout = const Duration(seconds: 10);
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<List<Country>> fetchAllCountries() async {
    final uri = Uri.parse('$_baseUrl/all?fields=name,capital,flags,region,population');
    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    _checkResponse(response);
    final data = jsonDecode(response.body) as List;
    return data.map((e) => Country.fromJson(e)).toList();
  }

  Future<List<Country>> searchByName(String name) async {
    final uri = Uri.parse('$_baseUrl/name/$name');
    final response = await http.get(uri, headers: _headers).timeout(_timeout);
    _checkResponse(response);
    final data = jsonDecode(response.body) as List;
    return data.map((e) => Country.fromJson(e)).toList();
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw ApiException('Error ${response.statusCode}: ${response.reasonPhrase}');
    }
  }
}
