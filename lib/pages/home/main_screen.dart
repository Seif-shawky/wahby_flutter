import 'package:flutter/material.dart';
import 'package:tasks/navigation/app_routes.dart';
import 'package:tasks/pages/news/news_list_page.dart';
import 'package:tasks/pages/favourites/favourites_page.dart';
import 'package:tasks/utils/shared_prefs_helper.dart';
import 'package:tasks/utils/database_helper.dart';
import 'package:tasks/models/news_item.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final _dbHelper = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _toggleFavourite(String title) async {
    final isFav = await _dbHelper.isFavourite(title);
    
    if (isFav) {
      await _dbHelper.removeFavouriteByTitle(title);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Removed from favourites'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      final newsItem = NewsItem(
        title: title,
        description: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
        imageUrl: 'https://picsum.photos/seed/${title.hashCode}/800/400',
      );
      await _dbHelper.addFavourite(newsItem);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Added to favourites'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
    setState(() {}); // Refresh UI
  }

  // News items for each menu
  final List<List<String>> _newsItems = [
    [
      'Major Technology Breakthrough Announced',
      'Flutter 4.0 Released',
      'AI Revolution in 2026',
    ],
    [
      'Business Merger of the Year',
      'Stock Market Hits Record High',
    ],
    [
      'Election Results 2026',
      'New Policy Announced',
    ],
    [
      'Olympics 2026 Preview',
      'World Cup Qualifiers',
    ],
  ];

  Widget _buildNewsListPage(int menuIndex, String title) {
    return NewsListPage(
      title: title,
      newsItems: _newsItems[menuIndex],
      onMenuSelected: (int idx) {
        setState(() {
          _selectedIndex = idx;
        });
      },
      onNewsSelected: (String newsTitle) {
        Navigator.of(context).pushNamed(
          AppRoutes.newsPage,
          arguments: {
            'onToggleFavourite': _toggleFavourite,
            'onMenuSelected': (int idx) {
              setState(() {
                _selectedIndex = idx;
              });
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            'newsTitle': newsTitle,
          },
        );
      },
      onToggleFavourite: _toggleFavourite,
      onLogout: _handleLogout,
    );
  }

  List<Widget> get _pages => [
        _buildNewsListPage(0, 'Home'),
        _buildNewsListPage(1, 'Business'),
        _buildNewsListPage(2, 'Politics'),
        _buildNewsListPage(3, 'Sports'),
        FavouritesPage(
          onToggleFavourite: _toggleFavourite,
          onMenuSelected: (int idx) {
            setState(() {
              _selectedIndex = idx;
            });
          },
          onLogout: _handleLogout,
        ),
      ];

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await SharedPrefsHelper.clearUserData();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
    );
  }
}
