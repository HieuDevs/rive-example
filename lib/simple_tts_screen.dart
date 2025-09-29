import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart' hide LinearGradient, RadialGradient;
import 'package:flutter_tts/flutter_tts.dart';

class SimpleTtsScreen extends StatefulWidget {
  const SimpleTtsScreen({super.key});

  @override
  State<SimpleTtsScreen> createState() => _SimpleTtsScreenState();
}

class _SimpleTtsScreenState extends State<SimpleTtsScreen> {
  final TextEditingController _textController = TextEditingController();
  final FlutterTts _flutterTts = FlutterTts();
  Artboard? riveArtboard;
  RiveAnimationController? _talkingController;
  RiveAnimationController? _blinkingController;
  bool isSpeaking = false;
  String currentState = "IDLE";

  @override
  void initState() {
    super.initState();
    _initRive();
    _initTts();
  }

  Future<void> _initRive() async {
    try {
      final data = await rootBundle.load('assets/character.riv');
      final file = RiveFile.import(data);
      final artboard = file.mainArtboard;

      _blinkingController = SimpleAnimation('Blinking');
      _talkingController = SimpleAnimation('Talking');
      artboard.addController(_blinkingController!);

      setState(() {
        riveArtboard = artboard;
      });
    } catch (e) {
      print('Rive initialization error: $e');
    }
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() {
      setState(() {
        isSpeaking = true;
        currentState = "SPEAKING";
      });
      _startTalkingAnimation();
    });

    _flutterTts.setCompletionHandler(() {
      setState(() {
        isSpeaking = false;
        currentState = "IDLE";
      });
      _stopTalkingAnimation();
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() {
        isSpeaking = false;
        currentState = "ERROR";
      });
      _stopTalkingAnimation();
    });
  }

  void _startTalkingAnimation() {
    if (riveArtboard != null) {
      _talkingController = SimpleAnimation('Talking');
      riveArtboard!.addController(_talkingController!);
    }
  }

  void _stopTalkingAnimation() {
    if (_talkingController != null) {
      _talkingController!.isActive = false;
    }
  }

  Future<void> _speakText() async {
    final text = _textController.text.trim();
    if (text.isNotEmpty && !isSpeaking) {
      await _flutterTts.speak(text);
    }
  }

  Future<void> _stopSpeaking() async {
    await _flutterTts.stop();
    setState(() {
      isSpeaking = false;
      currentState = "IDLE";
    });
    _stopTalkingAnimation();
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 1200;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0F0C29),
              const Color(0xFF24243e),
              const Color(0xFF302B63),
              const Color(0xFF0F3460),
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(isDesktop
                ? 32.0
                : isTablet
                    ? 24.0
                    : 16.0),
            child: Column(
              children: [
                // AI-Style Header
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.15),
                        Colors.white.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Colors.cyan.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.cyan, Colors.blue],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.cyan.withOpacity(0.3),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Text(
                                '@HieuBui',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isDesktop
                                      ? 26
                                      : isTablet
                                          ? 22
                                          : 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.cyan.withOpacity(0.5),
                                      offset: const Offset(0, 0),
                                      blurRadius: 10,
                                    ),
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      offset: const Offset(2, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getStateColor().withOpacity(0.9),
                              _getStateColor().withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStateColor().withOpacity(0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _getStateColor().withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: _getStateColor().withOpacity(0.8),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              currentState,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                    height: isDesktop
                        ? 32
                        : isTablet
                            ? 24
                            : 16),

                // AI Character Display
                Expanded(
                  flex: isDesktop ? 3 : 2,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.12),
                          Colors.white.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.cyan.withOpacity(0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.withOpacity(0.15),
                          blurRadius: 30,
                          spreadRadius: 8,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: riveArtboard == null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Colors.cyan, Colors.blue],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.cyan.withOpacity(0.4),
                                          blurRadius: 20,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      strokeWidth: 4,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    'Initializing AI Character...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isDesktop ? 20 : 18,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Powered by Rive & Flutter TTS',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: isDesktop ? 14 : 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.cyan.withOpacity(0.1),
                                    Colors.transparent,
                                  ],
                                  center: Alignment.center,
                                  radius: 0.8,
                                ),
                              ),
                              child: Rive(
                                artboard: riveArtboard!,
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                  ),
                ),

                SizedBox(
                    height: isDesktop
                        ? 32
                        : isTablet
                            ? 24
                            : 16),

                // AI Controls Section
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.all(isDesktop
                          ? 28
                          : isTablet
                              ? 24
                              : 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.12),
                            Colors.white.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.cyan.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyan.withOpacity(0.1),
                            blurRadius: 25,
                            spreadRadius: 5,
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // AI Text Input
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.15),
                                  Colors.white.withOpacity(0.08),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.cyan.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: TextField(
                              controller: _textController,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                labelText: 'AI Text Input',
                                labelStyle: const TextStyle(
                                  color: Colors.cyan,
                                  fontWeight: FontWeight.w600,
                                ),
                                hintText: 'Enter text for AI character to speak...',
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.6),
                                  fontWeight: FontWeight.w400,
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Colors.cyan,
                                    width: 2,
                                  ),
                                ),
                                prefixIcon: Container(
                                  margin: const EdgeInsets.all(8),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Colors.cyan, Colors.blue],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.smart_toy,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              maxLines: 3,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _speakText(),
                            ),
                          ),
                          SizedBox(
                              height: isDesktop
                                  ? 28
                                  : isTablet
                                      ? 24
                                      : 20),

                          // AI Control Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildAIStyleButton(
                                onPressed: isSpeaking ? null : _speakText,
                                icon: Icons.record_voice_over,
                                label: 'AI Speak',
                                color: const Color(0xFF00E676),
                                isEnabled: !isSpeaking,
                                isDesktop: isDesktop,
                              ),
                              _buildAIStyleButton(
                                onPressed: isSpeaking ? _stopSpeaking : null,
                                icon: Icons.stop_circle,
                                label: 'Stop AI',
                                color: const Color(0xFFFF5252),
                                isEnabled: isSpeaking,
                                isDesktop: isDesktop,
                              ),
                            ],
                          ),

                          // AI Speaking Indicator
                          if (isSpeaking)
                            Container(
                              margin: const EdgeInsets.only(top: 24),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.cyan.withOpacity(0.2),
                                    Colors.blue.withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: Colors.cyan.withOpacity(0.5),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.cyan.withOpacity(0.2),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Colors.cyan, Colors.blue],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.cyan.withOpacity(0.6),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    'AI Character is speaking...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: isDesktop ? 16 : 14,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStateColor() {
    switch (currentState) {
      case 'SPEAKING':
        return Colors.green;
      case 'ERROR':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Widget _buildAIStyleButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    required Color color,
    required bool isEnabled,
    required bool isDesktop,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 25,
                  spreadRadius: 5,
                ),
              ]
            : null,
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            gradient: isEnabled
                ? LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.3),
                      Colors.white.withOpacity(0.1),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: isDesktop ? 26 : 22,
            color: isEnabled ? Colors.white : Colors.white.withOpacity(0.5),
          ),
        ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: isDesktop ? 18 : 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: isEnabled ? Colors.white : Colors.white.withOpacity(0.5),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? color : Colors.grey.withOpacity(0.3),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 36 : 28,
            vertical: isDesktop ? 18 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isEnabled ? color.withOpacity(0.5) : Colors.grey.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
