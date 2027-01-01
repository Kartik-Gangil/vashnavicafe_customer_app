import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:customer_app/shared/widgets/brand_mark.dart';

class SplashScreenRoute extends StatefulWidget {
  const SplashScreenRoute({super.key});

  @override
  State<SplashScreenRoute> createState() => _SplashScreenRouteState();
}

class _SplashScreenRouteState extends State<SplashScreenRoute> {
  static const _splashBg = Color(0xFFD55310);
  static const _splashDuration = Duration(milliseconds: 3000);
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _navTimer = Timer(_splashDuration, () {
        if (mounted) context.go('/login');
      });
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _splashBg,
      body: SizedBox.expand(
        child: Image.asset(
          'assets/images/splash.gif',
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const Center(
            child: BrandMark(size: 112),
          ),
        ),
      ),
    );
  }
}
