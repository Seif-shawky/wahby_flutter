
import 'package:flutter/material.dart';
import 'package:tasks/pages/settings/settings_page.dart';

class NewsSidebar extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final BuildContext parentContext;
  final void Function(int)? onMenuSelected;
  const NewsSidebar({super.key, required this.isDarkMode, required this.onThemeChanged, required this.parentContext, this.onMenuSelected});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.25,
            width: double.infinity,
            color: Colors.red,
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(24),
            child: const Text(
              'News Post',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              if (onMenuSelected != null) onMenuSelected!(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.business),
            title: const Text('Business'),
            onTap: () {
              Navigator.pop(context);
              if (onMenuSelected != null) onMenuSelected!(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance),
            title: const Text('Politics'),
            onTap: () {
              Navigator.pop(context);
              if (onMenuSelected != null) onMenuSelected!(2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sports),
            title: const Text('Sports'),
            onTap: () {
              Navigator.pop(context);
              if (onMenuSelected != null) onMenuSelected!(3);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: const Text('Favourites', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              if (onMenuSelected != null) onMenuSelected!(4);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.red),
            title: const Text('Settings', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              await Navigator.push(
                parentContext,
                MaterialPageRoute(
                  builder: (context) => SettingsPage(
                    isDarkMode: isDarkMode,
                    onThemeChanged: onThemeChanged,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
