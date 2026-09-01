import 'package:flutter/material.dart';

class ToggleListItem extends StatefulWidget {
  final Widget title;
  final Widget expandedTitle;
  final Widget content;
  final BoxDecoration? headerDecoration;
  final BoxDecoration? expandedHeaderDecoration;
  final Duration toggleAnimationDuration;
  final Widget? trailing;

  const ToggleListItem({
    super.key,
    required this.title,
    required this.expandedTitle,
    required this.content,
    this.headerDecoration,
    this.expandedHeaderDecoration,
    this.toggleAnimationDuration = const Duration(milliseconds: 400),
    this.trailing,
  });

  @override
  State<ToggleListItem> createState() => _ToggleListItemState();
}

class _ToggleListItemState extends State<ToggleListItem>
    with TickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _iconTurns;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.toggleAnimationDuration,
      vsync: this,
    );
    _iconTurns = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(10), // Matching user's radius
          child: AnimatedContainer(
            duration: widget.toggleAnimationDuration,
            decoration:
                _isExpanded
                    ? widget.expandedHeaderDecoration ?? widget.headerDecoration
                    : widget.headerDecoration,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: _isExpanded ? widget.expandedTitle : widget.title,
                ),
                if (widget.trailing != null)
                  RotationTransition(turns: _iconTurns, child: widget.trailing!)
                else
                  RotationTransition(
                    turns: _iconTurns,
                    child: const Icon(Icons.expand_more, size: 24),
                  ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: widget.toggleAnimationDuration,
          curve: Curves.easeInOut,
          child: _isExpanded ? widget.content : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
