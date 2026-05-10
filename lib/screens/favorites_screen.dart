import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    setState(() {
      favorites = favList.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    });
  }

  Future<void> _removeFavorite(int index) async {
    final prefs = await SharedPreferences.getInstance();
    favorites.removeAt(index);
    final encoded = favorites.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('favorites', encoded);

    if (!mounted) return; // ✅ safe context use
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Removed from favorites'),
        duration: Duration(seconds: 2),
      ),
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Colors.blue,
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                'No favorite countries yet.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadFavorites, // ✅ pull-to-refresh support
              child: ListView.builder(
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final country = favorites[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CachedNetworkImage(
                        imageUrl: country['flags']['png'],
                        width: 40,
                        height: 30,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const SizedBox(
                          width: 40,
                          height: 30,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                      title: Text(
                        country['name'],
                        style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
                      ),
                      subtitle: Text(
                        'Capital: ${country['capital']}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _removeFavorite(index),
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, '/detail', arguments: country)
                            .then((_) => _loadFavorites()); // ✅ refresh after returning
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
