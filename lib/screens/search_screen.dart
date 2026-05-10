import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/country_api_service.dart';
import '../models/country.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final CountryApiService apiService = CountryApiService();
  final ValueNotifier<Set<String>> favorites = ValueNotifier({});
  List<Country> results = [];
  bool isLoading = false;
  String errorMessage = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadFavorites(); // ✅ Step 1: Load favorites on start
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    favorites.value = favList.map((e) => jsonDecode(e)['name'] as String).toSet();
  }

  Future<void> _toggleFavorite(Country country) async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    final encodedCountry = jsonEncode({
      'name': country.name,
      'capital': country.capital,
      'flags': {'png': country.flagUrl},
      'region': country.region,
      'population': country.population,
      'area': country.area,
    });

    final isFavorite =
        favList.any((e) => jsonDecode(e)['name'] == country.name);

    if (isFavorite) {
      favList.removeWhere((e) => jsonDecode(e)['name'] == country.name);
    } else {
      favList.add(encodedCountry);
    }

    await prefs.setStringList('favorites', favList);
    favorites.value = favList.map((e) => jsonDecode(e)['name'] as String).toSet();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _search(query);
    });
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() {
        results = [];
        errorMessage = '';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = await apiService.searchByName(query);
      setState(() => results = data);
    } catch (e) {
      setState(() {
        results = [];
        errorMessage = '⚠️ Error: ${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Countries'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by country name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          if (isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage.isNotEmpty)
            Expanded(
              child: Center(
                child: Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            )
          else
            Expanded(
              child: ValueListenableBuilder<Set<String>>(
                valueListenable: favorites,
                builder: (context, favs, _) {
                  return ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final country = results[index];
                      final isFavorite = favs.contains(country.name);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: CachedNetworkImage(
                            imageUrl: country.flagUrl,
                            width: 40,
                            height: 30,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const SizedBox(
                              width: 40,
                              height: 30,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                          title: Text(
                            country.name,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.blueGrey),
                          ),
                          subtitle: Text(
                            'Capital: ${country.capital}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.star,
                                color: isFavorite
                                    ? Colors.yellow
                                    : Colors.grey),
                            onPressed: () => _toggleFavorite(country),
                          ),
                          onTap: () {
                            Navigator.pushNamed(context, '/detail', arguments: {
                              'name': country.name,
                              'capital': country.capital,
                              'flags': {'png': country.flagUrl},
                              'region': country.region,
                              'population': country.population,
                              'area': country.area,
                            }).then((_) => _loadFavorites()); // ✅ Step 2: refresh after returning
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
