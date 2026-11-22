import 'package:flutter/material.dart';

class AutoSizingTitle extends StatelessWidget {
  const AutoSizingTitle({required this.text, super.key, this.minFontSize = 16});

  final String text;
  final double minFontSize;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final baseStyle =
          Theme.of(context).appBarTheme.titleTextStyle ??
          Theme.of(context).textTheme.titleLarge!;
      final baseFontSize = baseStyle.fontSize ?? 22;
      final maxWidth = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : MediaQuery.sizeOf(context).width;
      var fontSize = _sizeFor(
        context,
        text,
        baseStyle,
        baseFontSize,
        minFontSize,
        maxWidth,
      );

      final fits = _fits(context, text, baseStyle, fontSize, maxWidth);
      return Text(
        text,
        maxLines: 1,
        overflow: fits ? TextOverflow.clip : TextOverflow.ellipsis,
        style: baseStyle.copyWith(fontSize: fontSize),
      );
    },
  );

  bool _fits(
    BuildContext context,
    String value,
    TextStyle style,
    double fontSize,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: style.copyWith(fontSize: fontSize),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: double.infinity);
    return painter.width <= maxWidth;
  }

  double _sizeFor(
    BuildContext context,
    String value,
    TextStyle style,
    double maxFontSize,
    double minimumFontSize,
    double maxWidth,
  ) {
    if (_fits(context, value, style, maxFontSize, maxWidth)) {
      return maxFontSize;
    }
    var low = minimumFontSize;
    var high = maxFontSize;
    while (high - low > .5) {
      final candidate = (low + high) / 2;
      if (_fits(context, value, style, candidate, maxWidth)) {
        low = candidate;
      } else {
        high = candidate;
      }
    }
    return _fits(context, value, style, high, maxWidth) ? high : low;
  }
}
