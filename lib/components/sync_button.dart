import 'package:flutter/material.dart';

class SyncButton extends StatefulWidget {
  final bool isSyncing;
  final VoidCallback onPressed;

  const SyncButton({
    super.key,
    required this.isSyncing,
    required this.onPressed,
  });

  @override
  State<SyncButton> createState() => _SyncButtonState();
}

class _SyncButtonState extends State<SyncButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(covariant SyncButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSyncing) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: RotationTransition(
        turns: _controller,
        child: const Icon(Icons.sync, color: Colors.white,),
      ),
      onPressed: widget.isSyncing ? null : widget.onPressed,
    );
  }
}
