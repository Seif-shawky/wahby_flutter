import 'package:flutter/material.dart';
import 'package:tasks/pages/news/news_sidebar.dart';
import 'package:tasks/utils/database_helper.dart';

class NewsPage extends StatefulWidget {
  final Future<void> Function(String) onToggleFavourite;
  final void Function(int)? onMenuSelected;
  final String newsTitle;
  const NewsPage({
    super.key,
    required this.onToggleFavourite,
    this.onMenuSelected,
    required this.newsTitle,
  });

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  bool isDarkMode = false;
  bool _isFavourite = false;
  bool _isLoading = true;
  final _dbHelper = DatabaseHelper.instance;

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
    // Check status after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFavouriteStatus();
    });
  }

  Future<void> _checkFavouriteStatus() async {
    if (!mounted) return;
    
    try {
      final isFav = await _dbHelper.isFavourite(widget.newsTitle);
      if (mounted) {
        setState(() {
          _isFavourite = isFav;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error checking favourite status: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleToggleFavourite() async {
    // Optimistically update UI
    final newState = !_isFavourite;
    setState(() {
      _isFavourite = newState;
    });
    
    // Perform actual operation in background
    widget.onToggleFavourite(widget.newsTitle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NewsSidebar(
        isDarkMode: isDarkMode,
        onThemeChanged: (val) {
          setState(() {
            isDarkMode = val;
          });
        },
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
              onPressed: () { Scaffold.of(context).openDrawer(); },
            ),
          ),
          IconButton(
            onPressed: () { Navigator.maybePop(context); },
            icon: const Icon(Icons.arrow_back, color: Colors.red),
          ),
        ],
      ),
      const Text(
        "News Details",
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
              // Sidebar menu buttons under News Details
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
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.newsTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.all(16), 
                child: Image.network(
                  "https://picsum.photos/800/400",
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Lorem ipsum dolor sit amet, consectetur adipiscing elit. "
                  "Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. "
                  "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris "
                  "nisi ut aliquip ex ea commodo consequat.\n\n"
                  "Duis aute irure dolor in reprehenderit in voluptate velit esse "
                  "cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat "
                  "cupidatat non proident, sunt in culpa qui officia deserunt "
                  "mollit anim id est laborum.\n\n"
                  "Curabitur pretium tincidunt lacus. Nulla gravida orci a odio. "
                  "Nullam varius, turpis et commodo pharetra, est eros bibendum elit, "
                  "nec luctus magna felis sollicitudin mauris.",
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        icon: Icon(
                          _isFavourite ? Icons.favorite : Icons.favorite_border,
                        ),
                        label: Text(
                          _isFavourite
                              ? 'Remove from Favourites'
                              : 'Add to Favourites',
                        ),
                        onPressed: _handleToggleFavourite,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isFavourite ? Colors.pink : Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
