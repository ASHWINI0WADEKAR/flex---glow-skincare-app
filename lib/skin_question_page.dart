import 'package:flutter/material.dart';
import 'home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuestionPage extends StatefulWidget {
  final String userName;
  const QuestionPage({Key? key, required this.userName}) : super(key: key);

  @override
  _QuestionPageState createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  int currentQuestionIndex = 0;
  List<String?> answers = List.filled(12, null);

  final List<Map<String, dynamic>> questions = [
    {"text": "What is your age range?", "type": "choice", "options": ["Below 15", "15-30", "30-50", "50+"]},
    {"text": "What is your gender?", "type": "choice", "options": ["Male", "Female", "Other"]},
    {
      "text": "Do you already know your skin type?",
      "type": "choice",
      "options": ["Oily", "Dry", "Normal", "Sensitive", "Combination", "I don’t know"]
    },
    {"text": "Do you notice excessive shine or oiliness within 1–2 hours after washing? "
        "(Does your face get shiny quickly after washing?)", "type": "yesno"},
    {"text": "Do you frequently experience breakouts or clogged pores? "
        "(Do you get pimples or blackheads often?)", "type": "yesno"},
    {"text": "After washing your face, does your skin feel tight or rough?"
        "(Does your face feel uncomfortable after washing?)", "type": "yesno"},
    {"text": "Do you have dry patches or flaky areas on your skin?"
        "(Is your skin peeling or rough in some spots?)", "type": "yesno"},
    {"text": "Do you feel burning, itching, or redness after applying skincare products?"
        "(Do products make your skin hurt or irritated?)", "type": "yesno"},
    {"text": "Do you get rashes or allergic reactions easily?"
        "(Does your skin react badly to things easily?)", "type": "yesno"},
    {"text": "Does your skin feel neither too oily nor too dry most of the time? "
        "(Does your skin feel just right most days?)", "type": "yesno"},
    {"text": "Do you experience oiliness in the T-zone but dryness on cheeks?"
        "(Is your forehead and nose oily but cheeks dry?)", "type": "yesno"},
  ];

  void nextQuestion(String? answer) {
    if (answer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This question is required!")),
      );
      return;
    }

  Future<void> _saveSkinTypeAndGoHome(String skinType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('skin_type', skinType);
    } catch (_) {}

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(
          userName: widget.userName,
          skinType: skinType,
        ),
      ),
    );
  }

    setState(() {
      answers[currentQuestionIndex] = answer;

      if (currentQuestionIndex == 2 && answer != "I don’t know") {
        _saveSkinTypeAndGoHome(answer!);
        return;
      }

      if (currentQuestionIndex < questions.length - 1) {
        currentQuestionIndex++;
      } else {
        String skinType = detectSkinType();
        _saveSkinTypeAndGoHome(skinType);
      }
    });
  }

  void previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
      });
    }
  }

  String detectSkinType() {
    bool q4 = answers[3] == "Yes";
    bool q5 = answers[4] == "Yes";
    bool q6 = answers[5] == "Yes";
    bool q7 = answers[6] == "Yes";
    bool q8 = answers[7] == "Yes";
    bool q9 = answers[8] == "Yes";
    bool q10 = answers[9] == "Yes";
    bool q11 = answers[10] == "Yes";

    if (q4 && q5) return "Oily";
    if (q6 && q7) return "Dry";
    if (q8 && q9) return "Sensitive";
    if (q10 && !q4 && !q6 && !q8) return "Normal";
    if (q11 && (q4 || q6)) return "Combination";
    return "Unknown";
  }

  @override
  Widget build(BuildContext context) {
    var question = questions[currentQuestionIndex];
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5E6D3),
              Color(0xFFE8D5C4),
              Color(0xFFDDBEA9),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    if (currentQuestionIndex > 0)
                      IconButton(
                        onPressed: previousQuestion,
                        icon: Icon(Icons.arrow_back, color: Color(0xFF8B5A3C)),
                        style: IconButton.styleFrom(
                          backgroundColor: Color(0xFFF8F3ED),
                          shape: CircleBorder(),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            "Question ${currentQuestionIndex + 1} of ${questions.length}",
                            style: TextStyle(
                              color: Color(0xFF8B5A3C),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: (currentQuestionIndex + 1) / questions.length,
                            backgroundColor: Color(0xFFCB997E).withOpacity(0.3),
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5A3C)),
                            minHeight: 4,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              // Question Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Question Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.help_outline,
                              size: 40,
                              color: Color(0xFF8B5A3C),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              question["text"],
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6F4E37),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Options
                      if (question["type"] == "choice")
                        Column(
                          children: (question["options"] as List<String>).map((option) {
                            bool isSelected = answers[currentQuestionIndex] == option;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      answers[currentQuestionIndex] = option;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Color(0xFF8B5A3C).withOpacity(0.1)
                                          : Color(0xFFF8F3ED),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected
                                            ? Color(0xFF8B5A3C)
                                            : Color(0xFFCB997E).withOpacity(0.5),
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected
                                                  ? Color(0xFF8B5A3C)
                                                  : Color(0xFFCB997E),
                                              width: 2,
                                            ),
                                            color: isSelected
                                                ? Color(0xFF8B5A3C)
                                                : Colors.transparent,
                                          ),
                                          child: isSelected
                                              ? Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                              : null,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            option,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: Color(0xFF6F4E37),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                      if (question["type"] == "yesno")
                        Row(
                          children: ["Yes", "No"].map((option) {
                            bool isSelected = answers[currentQuestionIndex] == option;
                            return Expanded(
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 6),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        answers[currentQuestionIndex] = option;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 20),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Color(0xFF8B5A3C)
                                            : Color(0xFFF8F3ED),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isSelected
                                              ? Color(0xFF8B5A3C)
                                              : Color(0xFFCB997E).withOpacity(0.5),
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: Text(
                                        option,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? Colors.white
                                              : Color(0xFF6F4E37),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),

              // Bottom Navigation
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    if (currentQuestionIndex > 0)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: previousQuestion,
                          icon: Icon(Icons.arrow_back, size: 18),
                          label: Text("Previous"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFCB997E),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    if (currentQuestionIndex > 0) const SizedBox(width: 16),
                    Expanded(
                      flex: currentQuestionIndex > 0 ? 1 : 2,
                      child: ElevatedButton.icon(
                        onPressed: () => nextQuestion(answers[currentQuestionIndex]),
                        icon: Icon(
                          currentQuestionIndex == questions.length - 1
                              ? Icons.check_circle
                              : Icons.arrow_forward,
                          size: 18,
                        ),
                        label: Text(
                          currentQuestionIndex == questions.length - 1
                              ? "Finish"
                              : "Next",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF8B5A3C),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
