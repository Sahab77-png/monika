import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/core/localization/app_locale.dart';
import 'package:monika/core/theme/app_theme.dart';
import 'package:monika/data/models/message.dart';
import 'package:monika/data/services/conversation_engine.dart';
import 'package:monika/presentation/screens/farewell_screen.dart';
import 'package:monika/presentation/widgets/monika_avatar.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final List<Message> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ConversationEngine _engine = ConversationEngine();
  final FlutterTts _tts = FlutterTts();

  Timer? _timer;
  int _remainingSeconds = 20 * 60;
  bool _isActive = true;
  bool _isAiTyping = false;
  bool _voiceEnabled = true;
  bool _ttsReady = false;

  MonikaMood _monikaMood = MonikaMood.idle;

  @override
  void initState() {
    super.initState();
    _initTts();
    _addMessage(AppStrings.senderMonika, AppLocale.t('monikaOpening'));
    _startTimer();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage(_ttsLangCode());
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.2);

      _tts.setStartHandler(() {
        if (mounted) {
          setState(() => _monikaMood = MonikaMood.happy);
        }
      });
      _tts.setCompletionHandler(() {
        if (mounted && _isActive) {
          setState(() => _monikaMood = MonikaMood.idle);
        }
      });
      _tts.setCancelHandler(() {
        if (mounted && _isActive) {
          setState(() => _monikaMood = MonikaMood.idle);
        }
      });
      _tts.setErrorHandler((_) {
        if (mounted && _isActive) {
          setState(() => _monikaMood = MonikaMood.idle);
        }
      });

      _ttsReady = true;
    } catch (_) {
      try {
        await _tts.setLanguage('en-US');
        _ttsReady = true;
      } catch (_) {
        _ttsReady = false;
      }
    }
  }

  String _ttsLangCode() {
    switch (AppLocale.currentLang) {
      case 'as':
        return 'as-IN';
      case 'bn':
        return 'bn-IN';
      case 'hi':
        return 'hi-IN';
      default:
        return 'en-US';
    }
  }

  Future<void> _speak(String sender, String text) async {
    if (!_voiceEnabled || !_ttsReady) return;
    if (sender == AppStrings.senderUser) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> _toggleVoice() async {
    setState(() => _voiceEnabled = !_voiceEnabled);
    if (!_voiceEnabled) {
      await _tts.stop();
    } else if (!_ttsReady) {
      await _initTts();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = _remainingSeconds - 1;
      setState(() => _remainingSeconds = next);
      if (next <= 0) {
        timer.cancel();
        _endConversation();
      }
    });
  }

  void _addMessage(String sender, String text) {
    if (!mounted) return;
    setState(() {
      _messages.add(Message.create(sender: sender, text: text));
    });
    _speak(sender, text);
  }

  Future<void> _sendText(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || !_isActive || _isAiTyping) return;

    _addMessage(AppStrings.senderUser, text);
    setState(() {
      _isAiTyping = true;
      _monikaMood = MonikaMood.listening;
    });

    final elapsed = 20 * 60 - _remainingSeconds;
    final replies = await _engine.respond(
      history: List<Message>.from(_messages),
      elapsedSeconds: elapsed,
      langCode: AppLocale.currentLang,
    );

    if (!mounted || !_isActive) return;

    _addMessage(replies[0].sender, replies[0].text);
    if (mounted) {
      setState(() {
        _isAiTyping = false;
        _monikaMood = MonikaMood.happy;
      });
    }
  }

  void _send() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    _sendText(text);
  }

  void _endConversation() {
    if (!_isActive) return;
    setState(() {
      _isActive = false;
      _isAiTyping = false;
      _monikaMood = MonikaMood.dancing;
    });

    _addMessage(AppStrings.senderMonika, AppLocale.t('farewellMonika1'));
    _addMessage(AppStrings.senderMonika, AppLocale.t('farewellMonika2'));
    _addMessage(AppStrings.senderMonika, AppLocale.t('farewellBoth'));

    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => FarewellScreen(messagesCount: _messages.length),
        ),
      );
    });
  }

  String _displayName(String sender) {
    if (sender == AppStrings.senderMonika) return AppLocale.t('monikaName');
    return '';
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _isActive = false;
    _timer?.cancel();
    _tts.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocale.t('monikaName')),
        actions: [
          IconButton(
            onPressed: _toggleVoice,
            icon: Icon(
              _voiceEnabled ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
            ),
          ),
          if (_isActive)
            TextButton(
              onPressed: _endConversation,
              child: Text(
                AppLocale.t('endButton'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Center(
              child: Text(
                _fmt(_remainingSeconds),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // মনিকাৰ এনিমেটেড Avatar (mood অনুসৰি)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Center(
              child: MonikaAvatar(
                mood: _monikaMood,
                size: 120,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, i) => _buildBubble(_messages[i]),
            ),
          ),
          if (_isAiTyping) _buildTypingIndicator(),
          if (_isActive) _buildQuickReplies(),
          if (_isActive) _buildInput(),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          MonikaAvatar(mood: _monikaMood, size: 28),
          const SizedBox(width: 8),
          Text(
            AppLocale.t('typingIndicator'),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReplies() {
    final quickReplies = AppLocale.quickReplies;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: quickReplies.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final reply = quickReplies[index];
          return ActionChip(
            label: Text(reply),
            backgroundColor: AppTheme.surfaceColor,
            onPressed: _isAiTyping ? null : () => _sendText(reply),
          );
        },
      ),
    );
  }

  Widget _buildBubble(Message m) {
    final isUser = m.sender == AppStrings.senderUser;
    final color = isUser ? AppTheme.primaryColor : AppTheme.monikaColor;

    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser)
            Text(
              _displayName(m.sender),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
          if (!isUser) const SizedBox(height: 4),
          Text(
            m.text,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ],
      ),
    );

    return Row(
      mainAxisAlignment:
          isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isUser) ...[
          MonikaAvatar(mood: _monikaMood, size: 32),
          const SizedBox(width: 8),
        ],
        bubble,
      ],
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: AppTheme.surfaceColor,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: AppLocale.t('inputHint'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppTheme.backgroundColor,
              ),
              onChanged: (_) {
                if (_monikaMood != MonikaMood.listening && _isActive) {
                  setState(() => _monikaMood = MonikaMood.listening);
                }
              },
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _isAiTyping ? null : _send,
            icon: const Icon(Icons.send),
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}