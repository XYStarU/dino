import 'package:flutter/material.dart';
import '../models/dino_model.dart';
import '../models/dino_data.dart';

class QuizPage extends StatefulWidget {
  final bool isEnglish;

  const QuizPage({super.key, required this.isEnglish});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> with SingleTickerProviderStateMixin {
  List<Dinosaur> dinosaurs = [];
  Dinosaur? currentDino;
  List<Dinosaur> options = [];
  int score = 0;
  int totalQuestions = 0;
  bool answered = false;
  bool? isCorrect;
  late AnimationController _celebrationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    dinosaurs = DinoData.getDinosaurs();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
    _generateQuestion();
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  void _generateQuestion() {
    setState(() {
      currentDino = (dinosaurs..shuffle()).first;
      options = List.from(dinosaurs)..shuffle();
      options = options.take(3).toList();
      if (!options.contains(currentDino)) {
        options[0] = currentDino!;
      }
      options.shuffle();
      answered = false;
      isCorrect = null;
    });
  }

  void _checkAnswer(Dinosaur selected) {
    if (answered) return;

    setState(() {
      answered = true;
      totalQuestions++;
      if (selected.id == currentDino!.id) {
        score++;
        isCorrect = true;
        _celebrationController.forward().then((_) {
          _celebrationController.reverse();
        });
      } else {
        isCorrect = false;
      }
    });

    Future.delayed(const Duration(seconds: 3), () {
      _generateQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dinoEmojis = ['🦕', '🦖'];
    final emoji = currentDino != null
        ? dinoEmojis[currentDino!.id.hashCode % 2]
        : '🦕';

    return Column(
      children: [
        _buildScoreBoard(),
        Expanded(
          child: currentDino == null
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.isEnglish ? 'Who is this dinosaur?' : '这是什么恐龙？',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF9A9E),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      _buildDinoDisplay(emoji),
                      const SizedBox(height: 40),
                      if (answered)
                        _buildAnswerFeedback()
                      else
                        ...options.map((dino) => _buildAnswerButton(dino)),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      padding: const EdgeInsets.all(24),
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
            _buildScoreItem(
              widget.isEnglish ? '⭐ Score' : '⭐ 得分',
              '$score',
            ),
            _buildScoreItem(
              widget.isEnglish ? '🎯 Questions' : '🎯 题目',
              '$totalQuestions',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 32,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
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
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF9A9E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDinoDisplay(String emoji) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              currentDino!.cardColor,
              currentDino!.cardColor.withOpacity(0.6),
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: currentDino!.cardColor.withOpacity(0.4),
              blurRadius: 25,
              offset: const Offset(0, 12),
              spreadRadius: 5,
            ),
          ],
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            duration: const Duration(seconds: 2),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Transform.rotate(
                angle: value * 0.1,
                child: Text(
                  emoji,
                  style: const TextStyle(
                    fontSize: 100,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerButton(Dinosaur dino) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        width: double.infinity,
        child: GestureDetector(
          onTap: () => _checkAnswer(dino),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  dino.cardColor,
                  dino.cardColor.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: dino.cardColor.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              dino.getName(widget.isEnglish),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerFeedback() {
    final feedbackEmoji = isCorrect! ? '🎉' : '😢';
    final feedbackColor = isCorrect!
        ? const Color(0xFF98D8C8)
        : const Color(0xFFFF9A9E);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: feedbackColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(35),
        border: Border.all(
          color: feedbackColor.withOpacity(0.5),
          width: 4,
        ),
      ),
      child: Column(
        children: [
          Text(
            feedbackEmoji,
            style: const TextStyle(fontSize: 60),
          ),
          const SizedBox(height: 16),
          Text(
            isCorrect!
                ? (widget.isEnglish ? 'Yay! Correct!' : '太棒了！答对了！')
                : (widget.isEnglish
                    ? 'Oops! It\'s ${currentDino!.getName(widget.isEnglish)}'
                    : '哎呀！这是${currentDino!.getName(widget.isEnglish)}'),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: feedbackColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
