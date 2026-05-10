/*import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'search_screen.dart';
import 'favorites_screen.dart'; // ✅ added
import 'history_screen.dart';   // ✅ added

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const SearchScreen(),
    const HistoryScreen(),   // ✅ replaced placeholder
    const FavoritesScreen(), // ✅ replaced placeholder
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        InstructionsHeader(),
        Expanded(child: CountryList()),
      ],
    );
  }
}

class CountryList extends StatefulWidget {
  const CountryList({super.key});

  @override
  State<CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<CountryList> {
  late Future<List<dynamic>> countries;
  final ValueNotifier<Set<String>> favorites = ValueNotifier({});
  int itemsToShow = 50;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    countries = fetchCountries();
    _scrollController.addListener(_onScroll);
    _loadFavorites(); // ✅ load favorites on start
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    favorites.value = favList.map((e) => jsonDecode(e)['name'] as String).toSet();
  }

  Future<void> _toggleFavorite(Map<String, dynamic> country) async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    final encodedCountry = jsonEncode({
      'name': country['name']['common'],
      'capital': (country['capital'] != null && country['capital'].isNotEmpty)
          ? country['capital'][0]
          : 'N/A',
      'flags': {'png': country['flags']['png'] ?? ''},
      'region': country['region'] ?? 'N/A',
      'population': country['population'],
      'area': country['area'],
    });

    final isFavorite =
        favList.any((e) => jsonDecode(e)['name'] == country['name']['common']);

    if (isFavorite) {
      favList.removeWhere((e) => jsonDecode(e)['name'] == country['name']['common']);
    } else {
      favList.add(encodedCountry);
    }

    await prefs.setStringList('favorites', favList);
    favorites.value = favList.map((e) => jsonDecode(e)['name'] as String).toSet();

    // ✅ safe context use
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isFavorite
            ? '${country['name']['common']} removed from favorites'
            : '${country['name']['common']} added to favorites'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<List<dynamic>> fetchCountries() async {
    final response = await http.get(
      Uri.parse(
          'https://restcountries.com/v3.1/all?fields=name,capital,flags,region,population,area'),
    );
    if (response.statusCode == 200) {
      return compute(parseAndSortCountries, response.body);
    } else {
      throw Exception('Failed with status: ${response.statusCode}');
    }
  }

  static List<dynamic> parseAndSortCountries(String responseBody) {
    final data = jsonDecode(responseBody) as List<dynamic>;
    data.sort((a, b) =>
        a['name']['common'].toString().compareTo(b['name']['common'].toString()));
    return data;
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      setState(() {
        itemsToShow = itemsToShow + 50;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: countries,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('⚠️ Error: ${snapshot.error}'));
        } else {
          final allCountries = snapshot.data!;
          final visibleCountries =
              allCountries.take(itemsToShow.clamp(0, allCountries.length)).toList();

          return ValueListenableBuilder<Set<String>>(
            valueListenable: favorites,
            builder: (context, favs, _) {
              return ListView.builder(
                controller: _scrollController,
                itemCount: visibleCountries.length,
                itemBuilder: (context, index) {
                  final country = visibleCountries[index];
                  final countryName = country['name']['common'];
                  final isFavorite = favs.contains(countryName);

                  return CountryTile(
                    country: country,
                    isFavorite: isFavorite,
                    onToggle: () => _toggleFavorite(country),
                    onRefreshFavorites: _loadFavorites, // ✅ callback added
                  );
                },
              );
            },
          );
        }
      },
    );
  }
}
class InstructionsHeader extends StatelessWidget {
  const InstructionsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        children: [
          Icon(Icons.home, size: 24, color: Colors.blueGrey),
          Text('Home Tab: Shows all countries',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          SizedBox(height: 12),
          Icon(Icons.search, size: 24, color: Colors.blueGrey),
          Text('Search Tab: Find countries by name',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          SizedBox(height: 12),
          Icon(Icons.history, size: 24, color: Colors.blueGrey),
          Text('History Tab: View previously opened countries',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          SizedBox(height: 12),
          Icon(Icons.star, size: 24, color: Colors.blueGrey),
          Text('Favorites Tab: Your saved countries',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          Divider(thickness: 1, color: Colors.grey),
        ],
      ),
    );
  }
}

class CountryTile extends StatelessWidget {
  final dynamic country;
  final bool isFavorite;
  final VoidCallback onToggle;
  final Future<void> Function()? onRefreshFavorites; // ✅ added callback

  const CountryTile({
    super.key,
    required this.country,
    required this.isFavorite,
    required this.onToggle,
    this.onRefreshFavorites, // ✅ added
  });

  @override
  Widget build(BuildContext context) {
    final countryName = country['name']['common'];

    return Card(
      key: Key(countryName),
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
          countryName,
          style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
        ),
        subtitle: Text(
          'Capital: ${country['capital'] != null && country['capital'].isNotEmpty ? country['capital'][0] : 'N/A'}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.star,
                  color: isFavorite ? Colors.yellow : Colors.grey),
              onPressed: onToggle,
            ),
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.blue),
              tooltip: 'Details',
              onPressed: () {
                Navigator.pushNamed(context, '/detail', arguments: {
                  'name': country['name']['common'] ?? 'N/A',
                  'capital': (country['capital'] != null &&
                          country['capital'].isNotEmpty)
                      ? country['capital'][0]
                      : 'N/A',
                  'flags': {'png': country['flags']['png'] ?? ''},
                  'region': country['region'] ?? 'N/A',
                  'population': country['population'] is int
                      ? country['population']
                      : int.tryParse(country['population'].toString()) ?? 0,
                  'area': country['area'] is num
                      ? country['area'].toDouble()
                      : double.tryParse(country['area'].toString()) ?? 0.0,
                }).then((_) {
                  // ✅ safely refresh favorites after returning
                  if (onRefreshFavorites != null) {
                    onRefreshFavorites!();
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}*/
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const SearchScreen(),
    const HistoryScreen(),
    const FavoritesScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        InstructionsHeader(),
        Expanded(child: CountryList()),
      ],
    );
  }
}

class CountryList extends StatefulWidget {
  const CountryList({super.key});

  @override
  State<CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<CountryList> {
  late Future<List<dynamic>> countries;
  final ValueNotifier<Set<String>> favorites = ValueNotifier({});
  int itemsToShow = 50;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    countries = fetchCountries();
    _scrollController.addListener(_onScroll);
    _loadFavorites();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favorites') ?? [];
    favorites.value = favList.map((e) => jsonDecode(e)['name'] as String).toSet();
  }

  Future<List<dynamic>> fetchCountries() async {
    final response = await http.get(
      Uri.parse(
          'https://restcountries.com/v3.1/all?fields=name,capital,flags,region,population,area'),
    );
    if (response.statusCode == 200) {
      return compute(parseAndSortCountries, response.body);
    } else {
      throw Exception('Failed with status: ${response.statusCode}');
    }
  }

  static List<dynamic> parseAndSortCountries(String responseBody) {
    final data = jsonDecode(responseBody) as List<dynamic>;
    data.sort((a, b) =>
        a['name']['common'].toString().compareTo(b['name']['common'].toString()));
    return data;
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      setState(() {
        itemsToShow = itemsToShow + 50;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: countries,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          // ✅ Friendly error message
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 48, color: Colors.blueGrey),
                const SizedBox(height: 12),
                const Text(
                  'No internet connection.\nPlease check your data and try again.',
                  style: TextStyle(fontSize: 16, color: Colors.blueGrey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      countries = fetchCountries();
                    });
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        } else {
          final allCountries = snapshot.data!;
          final visibleCountries =
              allCountries.take(itemsToShow.clamp(0, allCountries.length)).toList();
          return ValueListenableBuilder<Set<String>>(
            valueListenable: favorites,
            builder: (context, favs, _) {
              return ListView.builder(
                controller: _scrollController,
                itemCount: visibleCountries.length,
                itemBuilder: (context, index) {
                  final country = visibleCountries[index];
                  final countryName = country['name']['common'];
                  final isFavorite = favs.contains(countryName);

                  return CountryTile(
                    country: country,
                    isFavorite: isFavorite,
                    onToggle: () async {
                      final prefs = await SharedPreferences.getInstance();
                      final favList = prefs.getStringList('favorites') ?? [];
                      final encodedCountry = jsonEncode({
                        'name': country['name']['common'],
                        'capital': (country['capital'] != null &&
                                country['capital'].isNotEmpty)
                            ? country['capital'][0]
                            : 'N/A',
                        'flags': {'png': country['flags']['png'] ?? ''},
                        'region': country['region'] ?? 'N/A',
                        'population': country['population'],
                        'area': country['area'],
                      });

                      final isFav = favList.any(
                          (e) => jsonDecode(e)['name'] == country['name']['common']);

                      if (isFav) {
                        favList.removeWhere((e) =>
                            jsonDecode(e)['name'] == country['name']['common']);
                      } else {
                        favList.add(encodedCountry);
                      }

                      await prefs.setStringList('favorites', favList);
                      favorites.value =
                          favList.map((e) => jsonDecode(e)['name'] as String).toSet();

                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isFav
                              ? '$countryName removed from favorites'
                              : '$countryName added to favorites'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    onRefreshFavorites: _loadFavorites,
                  );
                },
              );
            },
          );
        }
      },
    );
  }
}

class InstructionsHeader extends StatelessWidget {
  const InstructionsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        children: [
          Icon(Icons.home, size: 24, color: Colors.blueGrey),
          Text('Home Tab: Shows all countries',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          SizedBox(height: 12),
          Icon(Icons.search, size: 24, color: Colors.blueGrey),
          Text('Search Tab: Find countries by name',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          SizedBox(height: 12),
          Icon(Icons.history, size: 24, color: Colors.blueGrey),
          Text('History Tab: View previously opened countries',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          SizedBox(height: 12),
          Icon(Icons.star, size: 24, color: Colors.blueGrey),
          Text('Favorites Tab: Your saved countries',
              style: TextStyle(fontSize: 14, color: Colors.blueGrey)),
          Divider(thickness: 1, color: Colors.grey),
        ],
      ),
    );
  }
}

class CountryTile extends StatelessWidget {
  final dynamic country;
  final bool isFavorite;
  final VoidCallback onToggle;
  final Future<void> Function()? onRefreshFavorites;

  const CountryTile({
    super.key,
    required this.country,
    required this.isFavorite,
    required this.onToggle,
    this.onRefreshFavorites,
  });

  @override
  Widget build(BuildContext context) {
    final countryName = country['name']['common'];

    return Card(
      key: Key(countryName),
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
          countryName,
          style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
        ),
        subtitle: Text(
          'Capital: ${country['capital'] != null && country['capital'].isNotEmpty ? country['capital'][0] : 'N/A'}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.star,
                  color: isFavorite ? Colors.yellow : Colors.grey),
              onPressed: onToggle,
            ),
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.blue),
              tooltip: 'Details',
              onPressed: () {
                Navigator.pushNamed(context, '/detail', arguments: {
                  'name': country['name']['common'] ?? 'N/A',
                  'capital': (country['capital'] != null &&
                          country['capital'].isNotEmpty)
                      ? country['capital'][0]
                      : 'N/A',
                  'flags': {'png': country['flags']['png'] ?? ''},
                  'region': country['region'] ?? 'N/A',
                  'population': country['population'] is int
                      ? country['population']
                      : int.tryParse(country['population'].toString()) ?? 0,
                  'area': country['area'] is num
                      ? country['area'].toDouble()
                      : double.tryParse(country['area'].toString()) ?? 0.0,
                }).then((_) {
                  if (onRefreshFavorites != null) {
                    onRefreshFavorites!();
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
