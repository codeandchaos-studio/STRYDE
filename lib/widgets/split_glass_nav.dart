import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/stryde_theme.dart';

class SplitGlassNavItem {
  final String id;
  final String label;
  final IconData icon;
  const SplitGlassNavItem({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class SplitGlassBottomNav extends StatelessWidget {
  final List<SplitGlassNavItem> items;
  final String activeId;
  final ValueChanged<String> onSelect;

  const SplitGlassBottomNav({
    super.key,
    required this.items,
    required this.activeId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final activeIdx = items.indexWhere((e) => e.id == activeId).clamp(0, items.length - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 62,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0x8E101210),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.65),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final totalW = constraints.maxWidth;
                // Reserve extra width for the expanded active label capsule
                final expandedW = (totalW * 0.34).clamp(108.0, 134.0);
                final compactW = (totalW - expandedW) / (items.length - 1);

                double leftOffset = 0;
                for (var i = 0; i < activeIdx; i++) {
                  leftOffset += compactW;
                }

                return Stack(
                  children: [
                    // Single persistent gliding translucent glass capsule
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 460),
                      curve: Curves.easeOutBack,
                      left: leftOffset,
                      top: 0,
                      bottom: 0,
                      width: expandedW,
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                StrydeColors.accent.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0.11),
                              ],
                            ),
                            border: Border.all(
                              color: StrydeColors.accent.withValues(alpha: 0.50),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: StrydeColors.accent.withValues(alpha: 0.16),
                                blurRadius: 18,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Expanding label tabs row
                    Row(
                      children: List.generate(items.length, (index) {
                        final item = items[index];
                        final isActive = index == activeIdx;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          width: isActive ? expandedW : compactW,
                          height: 50,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => onSelect(item.id),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedScale(
                                    scale: isActive ? 1.08 : 0.96,
                                    duration: const Duration(milliseconds: 280),
                                    curve: Curves.easeOutBack,
                                    child: Icon(
                                      item.icon,
                                      size: 20,
                                      color: isActive
                                          ? StrydeColors.accent
                                          : StrydeColors.lightGrey,
                                    ),
                                  ),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 360),
                                    curve: Curves.easeOutCubic,
                                    child: isActive
                                        ? Padding(
                                            padding: const EdgeInsets.only(left: 7),
                                            child: AnimatedOpacity(
                                              opacity: 1,
                                              duration: const Duration(milliseconds: 260),
                                              child: Text(
                                                item.label,
                                                maxLines: 1,
                                                overflow: TextOverflow.fade,
                                                softWrap: false,
                                                style: const TextStyle(
                                                  color: StrydeColors.accent,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
