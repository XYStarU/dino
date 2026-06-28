import 'package:flutter/material.dart';
import 'dino_list_page.dart';
import 'quiz_page.dart';
import 'memory_game_page.dart';

class HomePage extends StatefulWidget {
  final bool isEnglish;
  final Function(bool) toggleLanguage;

  const HomePage({
    super.key,
    required this.isEnglish,
    required this.toggleLanguage,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _pages.addAll([
      DinoListPage(isEnglish: widget.isEnglish),
      QuizPage(isEnglish: widget.isEnglish),
      MemoryGamePage(isEnglish: widget.isEnglish),
    ]);

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.1).chain(
      CurveTween(curve: Curves.elasticOut),
    ).animate(_bounceController);

    _bounceController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pages.clear();
    _pages.addAll([
      DinoListPage(isEnglish: widget.isEnglish),
      QuizPage(isEnglish: widget.isEnglish),
      MemoryGamePage(isEnglish: widget.isEnglish),
    ]);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _pages[_currentIndex]),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _bounceAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _bounceAnimation.value,
                    child: child,
                  );
                },
                child: const Text(
                  '🦕',
                  style: TextStyle(fontSize: 50),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                widget.isEnglish ? 'Dino World' : '恐龙世界',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black26,
                      offset: Offset(3, 3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              AnimatedBuilder(
                animation: _bounceAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _bounceAnimation.value,
                    child: child,
                  );
                },
                child: const Text(
                  '🦖',
                  style: TextStyle(fontSize: 50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLanguageButton(),
        ],
      ),
    );
  }

  Widget _buildLanguageButton() {
    return GestureDetector(
      onTap: () => widget.toggleLanguage(!widget.isEnglish),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          widget.isEnglish ? '中文 🌟' : 'EN 🌟',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFFF9A9E),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(
              index: 0,
              icon: '📚',
              label: widget.isEnglish ? 'Dinos' : '图鉴',
            ),
            _buildNavItem(
              index: 1,
              icon: '🎯',
              label: widget.isEnglish ? 'Quiz' : '问答',
            ),
            _buildNavItem(
              index: 2,
              icon: '🎮',
              label: widget.isEnglish ? 'Match' : '配对',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFF9A9E).withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              icon,
              style: TextStyle(
                fontSize: isSelected ? 40 : 32,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? const Color(0xFFFF9A9E)
                    : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
