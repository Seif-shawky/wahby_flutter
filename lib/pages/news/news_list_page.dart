import 'package:flutter/material.dart';
import 'package:tasks/pages/news/news_sidebar.dart';
import 'package:tasks/utils/database_helper.dart';

class NewsListPage extends StatefulWidget {
  final String title;
  final List<String> newsItems;
  final void Function(String) onNewsSelected;
  final void Function(int)? onMenuSelected;
  final Future<void> Function(String) onToggleFavourite;
  final VoidCallback? onLogout;
  final bool isDarkMode;
  final ValueChanged<bool>? onThemeChanged;

  const NewsListPage({
    super.key,
    required this.title,
    required this.newsItems,
    required this.onNewsSelected,
    this.onMenuSelected,
    required this.onToggleFavourite,
    this.onLogout,
    this.isDarkMode = false,
    this.onThemeChanged,
  });

  @override
  State<NewsListPage> createState() => _NewsListPageState();
}

class _NewsListPageState extends State<NewsListPage> {
  final _dbHelper = DatabaseHelper.instance;
  final Map<String, bool> _favouriteStatus = {};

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
    // Load favourite status in background without blocking UI
    _loadFavouriteStatus();
  }

  Future<void> _loadFavouriteStatus() async {
    try {
      // Load all favourites at once for better performance
      final favourites = await _dbHelper.getAllFavourites();
      final favouriteTitles = favourites.map((item) => item.title).toSet();
      
      if (mounted) {
        setState(() {
          for (final newsItem in widget.newsItems) {
            _favouriteStatus[newsItem] = favouriteTitles.contains(newsItem);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading favourite status: $e');
    }
  }

  Future<void> _handleToggleFavourite(String title) async {
    // Optimistically update UI
    final newState = !(_favouriteStatus[title] ?? false);
    setState(() {
      _favouriteStatus[title] = newState;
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
                    Text(
                      widget.title,
                      style: const TextStyle(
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
              // News cards
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.newsItems.length,
                itemBuilder: (context, index) {
                  final newsTitle = widget.newsItems[index];
                  final isFav = _favouriteStatus[newsTitle] ?? false;
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: 2,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          'https://picsum.photos/seed/${newsTitle.hashCode}/80/80',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        newsTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.pink : Colors.grey,
                            ),
                            onPressed: () => _handleToggleFavourite(newsTitle),
                            tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                      onTap: () => widget.onNewsSelected(newsTitle),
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
