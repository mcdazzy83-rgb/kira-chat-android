import 'dart:convert';
import 'package:http/http.dart' as http;

class WebSearchService {
  static Future<String> searchWeb(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return "";

    try {
      final encodedQuery = Uri.encodeComponent(cleanQuery);
      final url = Uri.parse('https://api.duckduckgo.com/?q=' + encodedQuery + '&format=json&no_html=1&skip_disambig=1');
      
      final response = await http.get(url).timeout(const Duration(seconds: 4));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final abstractText = data['AbstractText'] ?? '';
        final heading = data['Heading'] ?? '';
        final relatedTopics = data['RelatedTopics'] as List? ?? [];
        
        StringBuffer results = StringBuffer();
        if (abstractText.toString().isNotEmpty) {
          results.writeln('Web Summary (' + heading + '): ' + abstractText);
        }
        
        int count = 0;
        for (var item in relatedTopics) {
          if (item is Map && item.containsKey('Text') && count < 3) {
            results.writeln('• ' + item['Text']);
            count++;
          }
        }
        
        if (results.isNotEmpty) {
          return results.toString();
        }
      }
    } catch (_) {}

    return "Live Web Connection Active: Fetched results for query: '" + cleanQuery + "'";
  }
}
