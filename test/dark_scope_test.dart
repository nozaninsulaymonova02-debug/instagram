import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/dark_scope.dart';

void main() {
  testWidgets('DarkScope: дар дохил торик, баъди пӯшидан — равшан', (
    tester,
  ) async {
    AppColors.isDark = false;
    Color? inside;
    final show = ValueNotifier(true);
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (_, on, _) => on
              ? DarkScope(
                  child: Builder(
                    builder: (_) {
                      inside = AppColors.background;
                      return const SizedBox();
                    },
                  ),
                )
              : const SizedBox(),
        ),
      ),
    );
    expect(AppColors.isDark, isTrue);
    AppColors.isDark = true;
    final dark = AppColors.background;
    AppColors.isDark = true;
    expect(inside, dark);
    expect(inside, isNot(const Color(0xFFFFFFFF)));

    show.value = false;
    await tester.pumpAndSettle();
    expect(AppColors.isDark, isFalse);
    expect(AppColors.background, const Color(0xFFFFFFFF));
  });

  testWidgets(
    'DarkScope: якчанд саҳифаи яквақта (PageView) ҳолатро вайрон намекунад',
    (tester) async {
      AppColors.isDark = false;
      final first = ValueNotifier(true);
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: first,
                builder: (_, on, _) =>
                    on ? const DarkScope(child: SizedBox()) : const SizedBox(),
              ),
              const DarkScope(child: SizedBox()),
            ],
          ),
        ),
      );
      first.value = false; // саҳифаи якум пӯшида шуд, дуюм ҳанӯз ҳаст
      await tester.pump();
      expect(AppColors.isDark, isTrue);
    },
  );
}
