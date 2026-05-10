import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  Future<void> _addToHistory(Map<String, dynamic> country) async {
    final prefs = await SharedPreferences.getInstance();
    final histList = prefs.getStringList('history') ?? [];

    // Avoid duplicates
    final exists = histList.any((e) => jsonDecode(e)['name'] == country['name']);
    if (!exists) {
      histList.add(jsonEncode(country));
      await prefs.setStringList('history', histList);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Retrieve arguments safely
    final country =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (country == null) {
      return const Scaffold(
        body: Center(child: Text('No country data provided')),
      );
    }

    // ✅ Extract fields safely with fallbacks
    final String name = country['name'] ?? 'N/A';
    final String capital = country['capital'] ?? 'N/A';
    final String region = country['region'] ?? 'N/A';
    final int population = country['population'] is int
        ? country['population']
        : int.tryParse(country['population'].toString()) ?? 0;
    final double area = country['area'] is num
        ? country['area'].toDouble()
        : double.tryParse(country['area'].toString()) ?? 0.0;
    final String flagUrl = country['flags']?['png'] ?? '';

    // ✅ Save to history when details are opened
    _addToHistory({
      'name': name,
      'capital': capital,
      'region': region,
      'population': population,
      'area': area,
      'flags': {'png': flagUrl},
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CachedNetworkImage(
              imageUrl: flagUrl,
              width: 160,
              height: 100,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  const CircularProgressIndicator(strokeWidth: 2),
              errorWidget: (context, url, error) =>
                  const Icon(Icons.error, size: 48),
            ),
            const SizedBox(height: 20),
            Text(
              name,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 10),
            _buildDetailRow(Icons.location_city, 'Capital', capital),
            _buildDetailRow(Icons.public, 'Region', region),
            _buildDetailRow(Icons.people, 'Population', population.toString()),
            _buildDetailRow(Icons.map, 'Area', '${area.toStringAsFixed(2)} km²'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.blueGrey),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
