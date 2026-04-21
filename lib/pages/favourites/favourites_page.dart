import 'package:flutter/material.dart';
import 'package:tasks/navigation/app_routes.dart';
import 'package:tasks/pages/news/news_sidebar.dart';
import 'package:tasks/utils/database_helper.dart';
import 'package:tasks/models/news_item.dart';

class FavouritesPage extends StatefulWidget {
  final Future<void> Function(String) onToggleFavourite;
  final void Function(int)? onMenuSelected;
  final VoidCallback? onLogout;
  final bool isDarkMode;
  final ValueChanged<bool>? onThemeChanged;

  const FavouritesPage({
    super.key,
    required this.onToggleFavourite,
    this.onMenuSelected,
    this.onLogout,
    this.isDarkMode = false,
    this.onThemeChanged,
  });

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  final _dbHelper = DatabaseHelper.instance;
  List<NewsItem> _favourites = [];
  bool _isLoading = true;

  Widget _buildQuickMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Only load when favourites tab is actually viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavourites();
    });
  }

  Future<void> _loadFavourites() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final favourites = await _dbHelper.getAllFavourites();
      if (mounted) {
        setState(() {
          _favourites = favourites;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading favourites: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleToggleFavourite(String title) async {
    // Optimistically remove from UI
    setState(() {
      _favourites.removeWhere((item) => item.title == title);
    });
    
    // Perform actual operation in background
    widget.onToggleFavourite(title);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NewsSidebar(
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged ?? (v) {},
        parentContext: context,
        onMenuSelected: widget.onMenuSelected,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: Colors.red.shade50,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu, color: Colors.red),
                            onPressed: () {
                              Scaffold.of(context).openDrawer();
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.red),
                          onPressed: widget.onLogout,
                          tooltip: 'Logout',
                        ),
                      ],
                    ),
                    const Text(
                      'Favourites',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Sidebar menu buttons under header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildQuickMenuButton(
                      icon: Icons.home,
                      label: 'Home',
                      onPressed: widget.onMenuSelected != null ? () => widget.onMenuSelected!(0) : null,
                    ),
                    _buildQuickMenuButton(
                      icon: Icons.business,
                      label: 'Business',
                      onPressed: widget.onMenuSelected != null ? () => widget.onMenuSelected!(1) : null,
                    ),
                    _buildQuickMenuButton(
                      icon: Icons.account_balance,
                      label: 'Politics',
                      onPressed: widget.onMenuSelected != null ? () => widget.onMenuSelected!(2) : null,
                    ),
                    _buildQuickMenuButton(
                      icon: Icons.sports,
                      label: 'Sports',
                      onPressed: widget.onMenuSelected != null ? () => widget.onMenuSelected!(3) : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 100),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : _favourites.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 100),
                          child: Center(
                            child: Text('No favourites yet.'),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _favourites.length,
                          itemBuilder: (context, index) {
                            final newsItem = _favourites[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    newsItem.imageUrl ?? 'https://picsum.photos/seed/${newsItem.title.hashCode}/80/80',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                title: Text(
                                  newsItem.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.favorite,
                                        color: Colors.pink,
                                      ),
                                      onPressed: () => _handleToggleFavourite(newsItem.title),
                                      tooltip: 'Remove from favourites',
                                    ),
                                  ],
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    AppRoutes.newsPage,
                                    arguments: {
                                      'onToggleFavourite': widget.onToggleFavourite,
                                      'onMenuSelected': (int idx) {
                                        if (widget.onMenuSelected != null) widget.onMenuSelected!(idx);
                                        Navigator.of(context).popUntil((route) => route.isFirst);
                                      },
                                      'newsTitle': newsItem.title,
                                    },
                                  );
                                },
                              ),
                            );
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }
}
