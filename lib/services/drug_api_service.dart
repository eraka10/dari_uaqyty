import 'dart:async'; // TimeoutException
import 'dart:convert'; // jsonDecode
import 'dart:io'; // SocketException
import 'package:http/http.dart' as http;
import '../models/drug_info.dart';

// REST API қатесі: пайдаланушыға көрсетілетін түсінікті мәтін
class DrugApiException implements Exception {
  final String message;

  DrugApiException(this.message);

  @override
  String toString() => message;
}

// REST API (№9 практика): openFDA ашық сервисінен дәрі анықтамасын алу
// Мысал сұраныс: https://api.fda.gov/drug/label.json?search=openfda.generic_name:"ibuprofen"&limit=1
class DrugApiService {
  static const _host = 'api.fda.gov';
  static const _path = '/drug/label.json';

  Future<DrugInfo> fetchDrugInfo(String latinName) async {
    final name = latinName.trim().toLowerCase();
    final uri = Uri.https(_host, _path, {
      // Халықаралық НЕМЕСЕ сауда атауы бойынша іздеу
      'search': 'openfda.generic_name:"$name" openfda.brand_name:"$name"',
      'limit': '1',
    });

    final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 12)); // HTTP GET
    } on SocketException {
      throw DrugApiException('Интернет байланысы жоқ. Желіні тексеріп, қайталаңыз');
    } on http.ClientException {
      throw DrugApiException('Интернет байланысы жоқ. Желіні тексеріп, қайталаңыз');
    } on TimeoutException {
      throw DrugApiException('Сервер жауап бермеді. Кейінірек қайталаңыз');
    }

    if (response.statusCode == 404) {
      throw DrugApiException('«$latinName» бойынша анықтама табылмады');
    }
    if (response.statusCode != 200) {
      throw DrugApiException('Сервер қатесі (код ${response.statusCode})');
    }

    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        throw DrugApiException('«$latinName» бойынша анықтама табылмады');
      }
      return DrugInfo.fromJson(results.first as Map<String, dynamic>);
    } on FormatException {
      throw DrugApiException('Сервер жауабының форматы қате');
    }
  }
}
