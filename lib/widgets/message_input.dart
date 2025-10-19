import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MessageInput extends StatefulWidget {
  final Function(String) onSend;
  final bool enabled;

  const MessageInput({
    super.key,
    required this.onSend,
    this.enabled = true,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();

  void _send() {
    if (_controller.text.trim().isNotEmpty && widget.enabled) {
      widget.onSend(_controller.text);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled,
              decoration: InputDecoration(
                hintText:
                    widget.enabled ? 'Type a message...' : 'Please wait...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: widget.enabled ? (_) => _send() : null,
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: widget.enabled ? _send : null,
            icon: Icon(
              Icons.send,
              color: widget.enabled
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
            ),
            iconSize: 28,
          )
              .animate(target: widget.enabled ? 1 : 0)
              .scale(duration: 300.ms)
              .fadeIn(),
        ],
      ),
    ).animate().slideY(begin: 0.5, duration: 400.ms).fadeIn();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
