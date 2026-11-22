import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:powergym_mobile/widgets/auto_sizing_title.dart';

void main() {
  testWidgets('shrinks a long title inside a narrow constraint', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 140,
            child: AutoSizingTitle(text: 'Pembayaran Membership'),
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Pembayaran Membership'));
    expect(text.style?.fontSize, lessThan(22));
    expect(text.maxLines, 1);
  });

  testWidgets('keeps the theme size when the title fits', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 500,
            child: AutoSizingTitle(text: 'Pembayaran Membership'),
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Pembayaran Membership'));
    expect(text.style?.fontSize, 22);
  });

  testWidgets('AppBar title receives a compact size at 320 dp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            leading: const Icon(Icons.menu),
            title: const AutoSizingTitle(text: 'Pembayaran Membership'),
            actions: const [Icon(Icons.arrow_back), Icon(Icons.account_circle)],
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Pembayaran Membership'));
    expect(text.style?.fontSize, lessThan(22));
  });

  testWidgets('compact AppBar allocation preserves title below minimum bound', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            leadingWidth: 48,
            titleSpacing: 0,
            leading: const Icon(Icons.menu),
            title: const AutoSizingTitle(text: 'Pembayaran Membership'),
            actions: const [Icon(Icons.arrow_back), Icon(Icons.account_circle)],
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Pembayaran Membership'));
    expect(text.style?.fontSize, greaterThanOrEqualTo(16));
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('uses ellipsis only when the minimum size still cannot fit', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 40,
            child: AutoSizingTitle(text: 'Pembayaran Membership'),
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Pembayaran Membership'));
    expect(text.style?.fontSize, 16);
    expect(text.overflow, TextOverflow.ellipsis);
  });
}
