import 'package:flutter/material.dart';
import '../models/dino_model.dart';

class DinoDetailPage extends StatefulWidget {
  final Dinosaur dinosaur;
  final bool isEnglish;

  const DinoDetailPage({
    super.key,
    required this.dinosaur,
    required this.isEnglish,
  });

  @override
  State<DinoDetailPage> createState() => _DinoDetailPageState();
}

class _DinoDetailPageState extends State<DinoDetailPage> with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
    _bounceController.forward();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dinoEmojis = ['🦕', '🦖'];
    final emoji = dinoEmojis[widget.dinosaur.id.hashCode % 2];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              widget.dinosaur.cardColor,
              widget.dinosaur.cardColor.withOpacity(0.6),
              const Color(0xFFFFF5F5),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildDinoHero(emoji),
                      const SizedBox(height: 32),
                      _buildInfoCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 32,
                color: Color(0xFFFF9A9E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDinoHero(String emoji) {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (_bounceAnimation.value * 0.2),
          child: child,
        );
      },
      child: Hero(
        tag: 'dino-${widget.dinosaur.id}',
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.4),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 10,
              ),
              BoxShadow(
                color: widget.dinosaur.cardColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: TweenAnimationBuilder<double>(
              duration: const Duration(seconds: 3),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return Transform.rotate(
                  angle: value * 0.2,
                  child: Text(
                    emoji,
                    style: const TextStyle(
                      fontSize: 120,
                      shadows: [
                        Shadow(
                          blurRadius: 20,
                          color: Colors.black26,
                          offset: Offset(5, 5),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.dinosaur.getName(widget.isEnglish),
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: widget.dinosaur.cardColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildInfoChip(
                widget.isEnglish ? '📅 Period' : '📅 时期',
                widget.dinosaur.period,
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildInfoChip(
                widget.isEnglish ? '🍽️ Diet' : '🍽️ 食物',
                widget.dinosaur.diet,
              )),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: widget.dinosaur.cardColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('💫', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Text(
                      widget.isEnglish ? 'About' : '介绍',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: widget.dinosaur.cardColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.dinosaur.getDescription(widget.isEnglish),
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.dinosaur.cardColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: widget.dinosaur.cardColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: widget.dinosaur.cardColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
