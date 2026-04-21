import 'package:flutter/material.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('Contact Us'),
  backgroundColor: Colors.red, 
),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Email: news@example.com', style: TextStyle(fontSize: 18)),
            SizedBox(height: 16),
            Text('Phone: +1 234 567 890', style: TextStyle(fontSize: 18)),
            SizedBox(height: 16),
            Text('Website: www.newswebsite.com', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
