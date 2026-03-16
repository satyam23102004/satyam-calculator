import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for Full Screen control
import 'package:math_expressions/math_expressions.dart';
import 'dart:async';

// Global ValueNotifier to handle theme changes across different routes
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  // Ensure Flutter bindings are initialized before calling SystemChrome
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder listens to themeNotifier and rebuilds the app when it changes
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: currentMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    controller.forward();

    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const CalculatorPage(),
        ),
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: animation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.calculate,
                  size: 100,
                ),
                SizedBox(height: 20),
                Text(
                  "Satyam Calculator",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String expression = "";
  String result = "";
  List<String> history = [];
  bool isFullScreen = false;

  // Toggle full screen mode at the system level
  void toggleFullScreen() {
    setState(() {
      isFullScreen = !isFullScreen;
    });

    if (isFullScreen) {
      // Hides top status bar and bottom navigation bar
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      // Restores standard system UI
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  // Toggle App Theme
  void toggleTheme() {
    themeNotifier.value =
    themeNotifier.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  // Helper function to format numbers with commas
  String formatWithCommas(String text) {
    if (text.isEmpty) return text;
    return text.replaceAllMapped(RegExp(r'(\d+)(\.\d+)?'), (Match m) {
      String intPart = m.group(1)!;
      String? decPart = m.group(2);

      String formattedInt = intPart.replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m2) => '${m2[1]},');

      return decPart != null ? '$formattedInt$decPart' : formattedInt;
    });
  }

  void press(String text) {
    setState(() {
      if (text == "AC") {
        expression = "";
        result = "";
      } else if (text == "DEL") {
        if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
        }
      } else if (text == "=") {
        try {
          Parser p = Parser();
          Expression exp = p.parse(
              expression.replaceAll("×", "*").replaceAll("÷", "/"));
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);

          result = eval.toString();
          if (result.endsWith(".0")) {
            result = result.substring(0, result.length - 2);
          }
          history.insert(0, "$expression = $result");
        } catch (e) {
          result = "Error";
        }
      } else {
        expression += text;
      }
    });
  }

  Widget button(String text, Color color, Color textColor) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AnimatedButton(
          text: text,
          color: color,
          textColor: textColor,
          onTap: () => press(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Detect current theme mode from context
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic Colors based on the current theme
    final Color bgColor = isDark ? Colors.black : Colors.grey.shade100;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.white54 : Colors.black54;
    final Color buttonColor = isDark ? const Color(0xFF2A2A2A) : Colors.white;
    const Color orangeColor = Color(0xFFFF8000);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Minimize / Full Screen Toggle Button
                  GestureDetector(
                    onTap: toggleFullScreen,
                    child: Icon(
                        isFullScreen ? Icons.close_fullscreen : Icons.open_in_full,
                        color: textColor,
                        size: 20
                    ),
                  ),

                  // Name (Satyam Calculator)
                  Text(
                    "Satyam Calculator",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Theme Toggle Button
                  GestureDetector(
                    onTap: toggleTheme,
                    child: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode,
                      color: textColor,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Display Section
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatWithCommas(expression),
                      style: TextStyle(
                        fontSize: 32,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formatWithCommas(result),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Button Grid Section
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          button("AC", buttonColor, textColor),
                          button("%", buttonColor, textColor),
                          button("DEL", buttonColor, textColor),
                          button("÷", buttonColor, textColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          button("7", buttonColor, textColor),
                          button("8", buttonColor, textColor),
                          button("9", buttonColor, textColor),
                          button("×", buttonColor, textColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          button("4", buttonColor, textColor),
                          button("5", buttonColor, textColor),
                          button("6", buttonColor, textColor),
                          button("-", buttonColor, textColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          button("1", buttonColor, textColor),
                          button("2", buttonColor, textColor),
                          button("3", buttonColor, textColor),
                          button("+", buttonColor, textColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          button("00", buttonColor, textColor),
                          button("0", buttonColor, textColor),
                          button(".", buttonColor, textColor),
                          button("=", orangeColor, Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedButton extends StatefulWidget {
  final String text;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const AnimatedButton({
    super.key,
    required this.text,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> {
  double scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => scale = 0.9),
      onTapUp: (_) => setState(() => scale = 1),
      onTapCancel: () => setState(() => scale = 1),
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
          ),
          child: Center(
            child: widget.text == "DEL"
                ? Icon(
              Icons.backspace_outlined,
              color: widget.textColor,
              size: 24,
            )
                : Text(
              widget.text,
              style: TextStyle(
                fontSize: 26,
                color: widget.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}