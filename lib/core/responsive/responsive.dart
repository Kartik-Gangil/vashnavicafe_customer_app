import 'package:flutter/material.dart';

enum SizeClass { compact, regular, large }

const double kMaxContentWidth = 640.0;

SizeClass sizeClassOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w < 360) return SizeClass.compact;
  if (w < 600) return SizeClass.regular;
  return SizeClass.large;
}

double screenPadding(BuildContext context) =>
    sizeClassOf(context) == SizeClass.large ? 24 : 16;

int categoryColumns(BuildContext context) {
  final c = sizeClassOf(context);
  final w = MediaQuery.sizeOf(context).width;
  return switch (c) {
    SizeClass.compact => 2,
    SizeClass.regular => 3,
    SizeClass.large => w >= 900 ? 5 : 4,
  };
}

class ContentFrame extends StatelessWidget {
  const ContentFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          child: child,
        ),
      );
}
