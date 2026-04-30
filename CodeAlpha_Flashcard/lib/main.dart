import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const FlashCardApp());
}

class FlashCardApp extends StatelessWidget {
  const FlashCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FlashCardScreen(),
    );
  }
}

class FlashCard {
  String question;
  String answer;

  FlashCard(this.question, this.answer);
}

class FlashCardScreen extends StatefulWidget {
  const FlashCardScreen({super.key});

  @override
  State<FlashCardScreen> createState() => _FlashCardScreenState();
}

class _FlashCardScreenState extends State<FlashCardScreen>
    with SingleTickerProviderStateMixin {
  List<FlashCard> cards = [
    FlashCard("Newton’s First Law?", "An object remains at rest or motion unless acted upon by force."),
    FlashCard("Formula of Force?", "F = m × a"),
    FlashCard("Speed Formula?", "Speed = Distance / Time"),
  ];

  final List<Color> cardColors = [
    const Color(0xFFFFF3E0),
    const Color(0xFFE3F2FD),
    const Color(0xFFE8F5E9),
    const Color(0xFFFCE4EC),
  ];

  int index = 0;
  bool isFront = true;

  late AnimationController controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    animation = Tween<double>(begin: 0, end: pi).animate(controller);
  }

  void flipCard() {
    if (isFront) {
      controller.forward();
    } else {
      controller.reverse();
    }
    isFront = !isFront;
  }

  void nextCard() {
    if (index < cards.length - 1) {
      setState(() {
        index++;
        controller.reset();
        isFront = true;
      });
    }
  }

  void previousCard() {
    if (index > 0) {
      setState(() {
        index--;
        controller.reset();
        isFront = true;
      });
    }
  }

  void deleteCard() {
    if (cards.isNotEmpty) {
      setState(() {
        cards.removeAt(index);
        index = index > 0 ? index - 1 : 0;
        controller.reset();
        isFront = true;
      });
    }
  }

  void addCard() {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Flashcard"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qCtrl,
              decoration: const InputDecoration(labelText: "Question"),
            ),
            TextField(
              controller: aCtrl,
              decoration: const InputDecoration(labelText: "Answer"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                cards.add(FlashCard(qCtrl.text, aCtrl.text));
                index = cards.length - 1;
                controller.reset();
                isFront = true;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      body: Column(
        children: [
          // HEADER
          Container(
            height: 220,
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF5B5FEF),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: previousCard,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          color: Colors.white, size: 28),
                      onPressed: addCard,
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                      onPressed: nextCard,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Learning Physics Formulas",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Flashcard Quiz",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // FLASHCARD
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final isBack = animation.value > pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(animation.value),
                child: Container(
                  width: 300,
                  height: 220,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColors[index % cardColors.length],
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 8),
                      )
                    ],
                  ),
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(isBack ? pi : 0),
                    child: Center(
                      child: Text(
                        isBack ? cards[index].answer : cards[index].question,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: LinearProgressIndicator(
              value: (index + 1) / cards.length,
              backgroundColor: Colors.grey.shade300,
              color: const Color(0xFF5B5FEF),
            ),
          ),

          const SizedBox(height: 6),
          Text("${index + 1}/${cards.length}"),

          const SizedBox(height: 20),

          // FLIP BUTTON
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5B5FEF),
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: flipCard,
            child: const Text(
              "FLIP CARD",
              style: TextStyle(color: Colors.white),
            ),
          ),

          const SizedBox(height: 10),

          // DELETE BUTTON
          TextButton.icon(
            onPressed: deleteCard,
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text(
              "Delete Flashcard",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
