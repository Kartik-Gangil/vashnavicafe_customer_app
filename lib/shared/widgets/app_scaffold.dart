import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/responsive/responsive.dart';
import '../../core/theme/app_tokens.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.child,
    this.title,
    this.showBack = false,
    this.onBack,
    this.rightAction,
    this.rightLabel,
    this.onRightTap,
    this.stickyFooter,
    this.backgroundColor = AppColors.background,
    this.centerTitle = true,
  });

  final Widget child;
  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? rightAction;
  final String? rightLabel;
  final VoidCallback? onRightTap;
  final Widget? stickyFooter;
  final Color backgroundColor;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final hasHeader = title != null || showBack || rightAction != null || rightLabel != null;
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            if (hasHeader)
              Container(
                padding: EdgeInsets.symmetric(horizontal: screenPadding(context), vertical: 10),
                child: Row(
                  children: [
                    if (showBack)
                      InkWell(
                        onTap: onBack ??
                            () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/home');
                              }
                            },
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.chevron_left_rounded, size: 26, color: AppColors.textPrimary),
                        ),
                      )
                    else if (centerTitle && (rightAction != null || rightLabel != null))
                      const SizedBox(width: 38),
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    if (rightLabel != null)
                      InkWell(
                        onTap: onRightTap ?? onBack,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                          child: Text(
                            rightLabel!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    else if (rightAction != null)
                      rightAction!
                    else if (centerTitle && showBack)
                      const SizedBox(width: 38),
                  ],
                ),
              ),
            Expanded(child: child),
            if (stickyFooter != null) stickyFooter!,
          ],
        ),
      ),
    );
  }
}
