
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color purple = Color(0xFF7137C8);
  static const Color darkPurple = Color(0xFF35145F);
  static const Color gold = Color(0xFFFFC857);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SizedBox(height: 15),

          // Profile information
          Center(
            child: Container(
              height: 112,
              width: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [purple, darkPurple],
                ),
                border: Border.all(
                  color: gold,
                  width: 4,
                ),
              ),
              child: const Icon(
                Icons.person,
                size: 65,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              'Ador User',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
          ),

          const SizedBox(height: 5),

          const Center(
            child: Text(
              'ID: 100001',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),

          const SizedBox(height: 22),

          // User level
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [purple, darkPurple],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: gold,
                  size: 40,
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Level 1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Welcome to Ador Live',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Coins and friends
          Row(
            children: [
              _infoCard(
                Icons.monetization_on,
                '0',
                'My Coins',
              ),
              const SizedBox(width: 12),
              _infoCard(
                Icons.people,
                '0',
                'Friends',
              ),
            ],
          ),

          const SizedBox(height: 22),

          const Text(
            'Account Settings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),

          const SizedBox(height: 10),

          _menuItem(
            Icons.edit,
            'Edit Profile',
            () => _showMessage(context, 'Edit Profile'),
          ),

          _menuItem(
            Icons.account_balance_wallet,
            'My Wallet',
            () => _showMessage(context, 'My Wallet'),
          ),

          _menuItem(
            Icons.card_giftcard,
            'My Gifts',
            () => _showMessage(context, 'My Gifts'),
          ),

          _menuItem(
            Icons.workspace_premium,
            'VIP Membership',
            () => _showMessage(context, 'VIP Membership'),
          ),

          _menuItem(
            Icons.settings,
            'Settings',
            () => _showMessage(context, 'Settings'),
          ),

          _menuItem(
            Icons.help_outline,
            'Help & Support',
            () => _showMessage(context, 'Help & Support'),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  static Widget _infoCard(
    IconData icon,
    String value,
    String label,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: gold, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _menuItem(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: purple),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
        ),
        onTap: onTap,
      ),
    );
  }

  static void _showMessage(
    BuildContext context,
    String title,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title will be available soon.'),
      ),
    );
  }
}
