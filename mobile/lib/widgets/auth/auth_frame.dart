import 'package:flutter/material.dart';

import '../brand/rentloop_brand.dart';

class AuthFrame extends StatelessWidget {
  const AuthFrame({
    required this.title,
    required this.description,
    required this.children,
    super.key,
  });

  final String title;
  final String description;
  final List<Widget> children;

  static const _forest = Color(0xFF12483F);
  static const _cream = Color(0xFFF7F7F2);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: RentLoopWordmark(),
                ),
                const SizedBox(height: 23),
                _HeroPanel(title: title, description: description),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 21, 20, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: const Color(0xFFE5E9E5)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0B17342F),
                        blurRadius: 22,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 15,
                      color: Color(0xFF68766F),
                    ),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Hesabın ve kiralama sürecin güvende',
                        style: TextStyle(
                          color: Color(0xFF68766F),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.title, required this.description});

  final String title;
  final String description;

  static const _forest = Color(0xFF12483F);
  static const _orange = Color(0xFFE4A35B);

  @override
  Widget build(BuildContext context) => BrandPhotoBanner(
    image: 'assets/images/rentloop_camp_stream.webp',
    eyebrow: 'PAYLAŞ · KİRALA · YENİDEN KULLAN',
    title: title,
    caption: description,
    height: 226,
  );
}
