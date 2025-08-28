import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import 'dart:async';
import 'package:confetti/confetti.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  List<List<String>> _questions = []; // Changed to explicit String type
  int _currentIndex = 0;
  int _score = 0;
  bool _quizEnded = false;
  int _timer = 15;
  Timer? _countdown;
  late AnimationController _animationController;
  final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(seconds: 5),
  );
  bool _answerSelected = false;
  String? _selectedAnswer;
  String? _correctAnswer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    try {
      final rawData = await rootBundle.loadString('assets/quiz.csv');
      final List<List<dynamic>> listData = const CsvToListConverter().convert(
        rawData,
        eol: '\n',
      );

      // Convert and validate all data to strings
      final processedData = <List<String>>[];
      for (final row in listData.sublist(1)) {
        try {
          processedData.add(row.map((item) => item.toString()).toList());
        } catch (e) {
          debugPrint('Error processing row: $row. Error: $e');
        }
      }

      if (processedData.isEmpty) {
        throw Exception('No valid questions found in CSV');
      }

      setState(() {
        _questions = processedData..shuffle();
      });
      _startTimer();
    } catch (e) {
      debugPrint('Error loading quiz: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load quiz: ${e.toString()}')),
        );
      }
    }
  }

  void _startTimer() {
    if (!mounted) return;
    setState(() {
      _timer = 15;
      _answerSelected = false;
      _selectedAnswer = null;
      _correctAnswer = null;
    });
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _timer--;
        if (_timer == 0) {
          _revealAnswer(null);
        }
      });
    });
  }

  void _revealAnswer(String? selectedOption) {
    _countdown?.cancel();

    try {
      // Ensure we have a valid question index
      if (_currentIndex >= _questions.length) {
        debugPrint('Invalid question index: $_currentIndex');
        return;
      }

      final question = _questions[_currentIndex];
      if (question.length < 6) {
        debugPrint('Invalid question format: $question');
        return;
      }

      _correctAnswer = question[5];
      _selectedAnswer = selectedOption;

      setState(() {
        _answerSelected = true;
      });

      if (selectedOption == _correctAnswer) {
        _score++;
        _confettiController.play();
      }

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() {
          if (_currentIndex + 1 < _questions.length) {
            _currentIndex++;
            _startTimer();
          } else {
            _quizEnded = true;
          }
        });
      });
    } catch (e) {
      debugPrint('Error revealing answer: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error processing answer')),
        );
      }
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _animationController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Widget _buildResultScreen() {
    final percentage = (_questions.isNotEmpty)
        ? (_score / _questions.length) * 100
        : 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Quiz Completed!",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      percentage > 70
                          ? Colors.green
                          : percentage > 40
                          ? Colors.orange
                          : Colors.red,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      "$_score/${_questions.length}",
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${percentage.toStringAsFixed(1)}%",
                      style: TextStyle(fontSize: 24, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              percentage > 70
                  ? "Excellent! 🎉"
                  : percentage > 40
                  ? "Good job! 👍"
                  : "Keep practicing! 💪",
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                setState(() {
                  _currentIndex = 0;
                  _score = 0;
                  _quizEnded = false;
                  _questions.shuffle();
                });
                _startTimer();
              },
              child: const Text("Restart Quiz", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizScreen() {
    final question = _questions[_currentIndex];

    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  minHeight: 8,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Question ${_currentIndex + 1}/${_questions.length}",
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    _buildTimer(),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  question[0],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    children: [
                      for (int i = 1; i <= 4; i++)
                        _buildOptionButton(question[i], question[0]),
                    ],
                  ),
                ),
                if (_answerSelected)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _selectedAnswer == _correctAnswer
                          ? "Correct! 🎉"
                          : "Correct answer: $_correctAnswer",
                      style: TextStyle(
                        fontSize: 18,
                        color: _selectedAnswer == _correctAnswer
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(String option, String question) {
    final isSelected = _selectedAnswer == option;
    final isCorrect = _correctAnswer == option;

    Color getButtonColor() {
      if (!_answerSelected) return Colors.blue;
      if (isCorrect) return Colors.green;
      if (isSelected) return Colors.red;
      return Colors.blue;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: getButtonColor(),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _answerSelected ? null : () => _revealAnswer(option),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        String.fromCharCode(
                          64 + question.indexOf(option),
                        ), // A, B, C, D
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  if (_answerSelected && isCorrect)
                    const Icon(Icons.check_circle, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimer() {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: _timer / 15,
            strokeWidth: 6,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              _timer > 5 ? Colors.blue : Colors.red,
            ),
          ),
          Text(
            '$_timer',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _timer > 5
                  ? const Color.fromARGB(255, 33, 150, 243)
                  : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Programming Quiz"),
          centerTitle: true,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text("Loading quiz questions..."),
            ],
          ),
        ),
      );
    }

    return _quizEnded ? _buildResultScreen() : _buildQuizScreen();
  }
}
