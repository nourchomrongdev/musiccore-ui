import 'package:flutter/material.dart';

class SlidingText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const SlidingText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  State<SlidingText> createState() => _SlidingTextState();
}

class _SlidingTextState extends State<SlidingText> {
  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
        return Stack(
          alignment: Alignment.centerLeft,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: _MarqueeWidget(
        key: ValueKey(widget.text),
        text: widget.text,
        style: widget.style,
        textAlign: widget.textAlign ?? TextAlign.left,
      ),
    );
  }
}

class _MarqueeWidget extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const _MarqueeWidget({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
  });

  @override
  State<_MarqueeWidget> createState() => _MarqueeWidgetState();
}

class _MarqueeWidgetState extends State<_MarqueeWidget> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrolling());
  }

  void _startScrolling() async {
    if (!mounted || !_scrollController.hasClients) return;

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted || !_scrollController.hasClients) return;

    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    if (maxScrollExtent > 0) {
      while (mounted && _scrollController.hasClients) {
        await _scrollController.animateTo(
          maxScrollExtent,
          duration: Duration(milliseconds: (maxScrollExtent * 40).toInt()),
          curve: Curves.linear,
        );
        
        await Future.delayed(const Duration(seconds: 2));
        if (!mounted || !_scrollController.hasClients) break;
        
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOut,
        );
        
        await Future.delayed(const Duration(seconds: 3));
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
