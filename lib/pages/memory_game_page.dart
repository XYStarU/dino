import 'package:flutter/material.dart';
import '../models/dino_model.dart';
import '../models/dino_data.dart';

class MemoryGamePage extends StatefulWidget {
  final bool isEnglish;

  const MemoryGamePage({super.key, required this.isEnglish});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

class _MemoryGamePageState extends State<MemoryGamePage> with TickerProviderStateMixin {
  List<MemoryCard> cards = [];
  int? firstSelectedIndex;
  bool canFlip = true;
  int moves = 0;
  int matches = 0;
  late AnimationController _winController;
  late Animation<double> _confettiAnimation;

  @override
  void initState() {
    super.initState();
    _winController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _confettiAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _winController, curve: Curves.elasticOut),
    );
    _initGame();
  }

  @override
  void dispose() {
    _winController.dispose();
    super.dispose();
  }

  void _initGame() {
    final dinosaurs = DinoData.getDinosaurs()..shuffle();
    final selectedDinosaurs = dinosaurs.take(6).toList();
    cards = [];

    for (int i = 0; i < selectedDinosaurs.length; i++) {
      cards.add(MemoryCard(id: i, dinosaur: selectedDinosaurs[i]));
      cards.add(MemoryCard(id: i, dinosaur: selectedDinosaurs[i]));
    }

    cards.shuffle();
    setState(() {
      firstSelectedIndex = null;
      canFlip = true;
      moves = 0;
      matches = 0;
    });
  }

  void _onCardTap(int index) {
    if (!canFlip || cards[index].isMatched || cards[index].isFlipped) return;

    setState(() {
      cards[index].isFlipped = true;
    });

    if (firstSelectedIndex == null) {
      firstSelectedIndex = index;
    } else {
      moves++;
      canFlip = false;

      final first = cards[firstSelectedIndex!];
      final second = cards[index];

      if (first.id == second.id) {
        matches++;
        setState(() {
          first.isMatched = true;
          second.isMatched = true;
        });
        canFlip = true;
        firstSelectedIndex = null;

        if (matches == 6) {
          _winController.forward();
          _showWinDialog();
        }
      } else {
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() {
            first.isFlipped = false;
            second.isFlipped = false;
            firstSelectedIndex = null;
            canFlip = true;
          });
        });
      }
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _confettiAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _confettiAnimation.value,
                    child: child,
                  );
                },
                child: const Text('🎉', style: TextStyle(fontSize: 80)),
              ),
              const SizedBox(height: 24),
              Text(
                widget.isEnglish ? 'You Won!' : '你赢了！',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF9A9E),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.isEnglish
                    ? 'You used $moves moves!'
                    : '你用了 $moves 步！',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _winController.reset();
                  _initGame();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9A9E).withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.isEnglish ? 'Play Again! 🌟' : '再玩一次！🌟',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildStatsBar(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: cards.length,
              itemBuilder: (context, index) {
                return MemoryCardWidget(
                  card: cards[index],
                  onTap: () => _onCardTap(index),
                  index: index,
                );
              },
            ),
          ),
        ),
        _buildRestartButton(),
      ],
    );
  }

  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFE4E5), Color(0xFFFFF0F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem(
              widget.isEnglish ? '👆 Moves' : '👆 步数',
              '$moves',
            ),
            _buildStatItem(
              widget.isEnglish ? '✨ Matches' : '✨ 配对',
              '$matches/6',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF9A9E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestartButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GestureDetector(
        onTap: _initGame,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 48,
            vertical: 20,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
            ),
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF9A9E).withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔄', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Text(
                widget.isEnglish ? 'Restart' : '重新开始',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MemoryCard {
  final int id;
  final Dinosaur dinosaur;
  bool isFlipped = false;
  bool isMatched = false;

  MemoryCard({
    required this.id,
    required this.dinosaur,
  });
}

class MemoryCardWidget extends StatefulWidget {
  final MemoryCard card;
  final VoidCallback onTap;
  final int index;

  const MemoryCardWidget({
    super.key,
    required this.card,
    required this.onTap,
    required this.index,
  });

  @override
  State<MemoryCardWidget> createState() => _MemoryCardWidgetState();
}

class _MemoryCardWidgetState extends State<MemoryCardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(MemoryCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.isFlipped != oldWidget.card.isFlipped ||
        widget.card.isMatched != oldWidget.card.isMatched) {
      if (widget.card.isFlipped || widget.card.isMatched) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dinoEmojis = ['🦕', '🦖'];
    final emoji = dinoEmojis[widget.card.id % 2];

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final isFront = _flipAnimation.value < 0.5;
          final transformValue = isFront
              ? _flipAnimation.value * 3.14
              : (_flipAnimation.value - 1) * 3.14;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(transformValue),
            alignment: Alignment.center,
            child: isFront
                ? _buildBackCard()
                : Transform(
                    transform: Matrix4.identity()..rotateY(3.14),
                    alignment: Alignment.center,
                    child: _buildFrontCard(emoji),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildBackCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF9A9E).withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '❓',
          style: TextStyle(fontSize: 40),
        ),
      ),
    );
  }

  Widget _buildFrontCard(String emoji) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.card.dinosaur.cardColor,
            widget.card.dinosaur.cardColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: widget.card.dinosaur.cardColor.withOpacity(0.4),
            blurRadius: widget.card.isMatched ? 20 : 12,
            offset: const Offset(0, 6),
            spreadRadius: widget.card.isMatched ? 3 : 0,
          ),
        ],
        border: widget.card.isMatched
            ? Border.all(
                color: Colors.white.withOpacity(0.6),
                width: 4,
              )
            : null,
      ),
      child: Center(
        child: TweenAnimationBuilder<double>(
          duration: const Duration(seconds: 2),
          tween: Tween(begin: 0.0, end: 1.0),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Transform.rotate(
              angle: widget.card.isMatched ? value * 0.05 : 0,
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 45),
              ),
            );
          },
        ),
      ),
    );
  }
}
