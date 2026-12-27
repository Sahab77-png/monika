import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:monika/core/constants/app_strings.dart';
import 'package:monika/core/theme/app_theme.dart';
import 'package:monika/data/models/message.dart';
import 'package:monika/data/services/conversation_engine.dart';
import 'package:monika/presentation/screens/farewell_screen.dart';
import 'package:monika/presentation/widgets/character_avatar.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final List<Message> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ConversationEngine _engine = ConversationEngine();

  Timer? _timer;
  int _remainingSeconds = 20 * 60;
  bool _isActive = true;
  bool _isAiTyping = false;

  @override
  void initState() {
    super.initState();
    _addMessage(AppStrings.senderMonika, AppStrings.monikaOpening);
    _addMessage(AppStrings.senderManik, AppStrings.manikOpening);
    _startTimer();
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
  }

  Future<void> _sendText(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || !_isActive || _isAiTyping) return;

    _addMessage(AppStrings.senderUser, text);
    setState(() => _isAiTyping = true);

    final elapsed = 20 * 60 - _remainingSeconds;
    final replies = await _engine.respond(
      history: List<Message>.from(_messages),
      elapsedSeconds: elapsed,
    );

    if (!mounted || !_isActive) return;

    _addMessage(replies[0].sender, replies[0].text);
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted || !_isActive) return;

    _addMessage(replies[1].sender, replies[1].text);
    if (mounted) setState(() => _isAiTyping = false);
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
    });

    _addMessage(AppStrings.senderManik, AppStrings.farewellManik1);
    _addMessage(AppStrings.senderMonika, AppStrings.farewellMonika1);
    _addMessage(AppStrings.senderManik, AppStrings.farewellManik2);
    _addMessage(AppStrings.senderBoth, AppStrings.farewellBoth);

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
    if (sender == AppStrings.senderManik) return AppStrings.manikName;
    if (sender == AppStrings.senderMonika) return AppStrings.monikaName;
    if (sender == AppStrings.senderBoth) return AppStrings.bothName;
    return '';
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _isActive = false;
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monika'),
        actions: [
          if (_isActive)
            TextButton(
              onPressed: _endConversation,
              child: const Text(
                AppStrings.endButton,
                style: TextStyle(color: Colors.white),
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
        children: const [
          CharacterAvatar(sender: AppStrings.senderMonika, radius: 14),
          SizedBox(width: 8),
          Text(
            'মানিক আৰু মনিকা ভাবি আছে...',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReplies() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AppStrings.quickReplies.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final reply = AppStrings.quickReplies[index];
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
    final isManik = m.sender == AppStrings.senderManik;
    final isMonika = m.sender == AppStrings.senderMonika;

    Color color;
    if (isUser) {
      color = AppTheme.primaryColor;
    } else if (isManik) {
      color = AppTheme.manikColor;
    } else if (isMonika) {
      color = AppTheme.monikaColor;
    } else {
      color = AppTheme.bothColor;
    }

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
          CharacterAvatar(sender: m.sender, radius: 16),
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
                hintText: AppStrings.inputHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppTheme.backgroundColor,
              ),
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