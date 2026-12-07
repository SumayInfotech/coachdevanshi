import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/utils.dart';
import '../../main.dart';
import 'common_text.dart';

class AppTourStep {
  final GlobalKey targetKey;
  final String title;
  final String description;
  final IconData icon;
  final EdgeInsets padding;
  final double borderRadius;
  final bool isCircle;

  const AppTourStep({
    required this.targetKey,
    required this.title,
    required this.description,
    this.icon = Icons.auto_awesome_rounded,
    this.padding = const EdgeInsets.all(6),
    this.borderRadius = 20,
    this.isCircle = false,
  });
}

class AppTourController {
  OverlayEntry? _overlayEntry;
  bool _isShowing = false;

  bool get isShowing => _isShowing;

  void start({
    required BuildContext context,
    required List<AppTourStep> steps,
    required VoidCallback onFinish,
  }) {
    if (_isShowing || steps.isEmpty) return;

    final availableSteps = steps
        .where((s) => s.targetKey.currentContext != null)
        .toList();
    if (availableSteps.isEmpty) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _isShowing = true;
    _overlayEntry = OverlayEntry(
      builder: (_) => _AppTourOverlayWidget(
        steps: availableSteps,
        onDismiss: ({required bool completed}) {
          dismiss();
          onFinish();
        },
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  void dismiss() {
    if (!_isShowing) return;
    _isShowing = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _AppTourOverlayWidget extends StatefulWidget {
  final List<AppTourStep> steps;
  final void Function({required bool completed}) onDismiss;

  const _AppTourOverlayWidget({
    required this.steps,
    required this.onDismiss,
  });

  @override
  State<_AppTourOverlayWidget> createState() => _AppTourOverlayWidgetState();
}

class _AppTourOverlayWidgetState extends State<_AppTourOverlayWidget>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  Rect? _targetRect;
  bool _isTransitioning = false;

  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _prepareStep(0);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _prepareStep(int index) async {
    if (!mounted) return;
    if (index < 0 || index >= widget.steps.length) {
      widget.onDismiss(completed: true);
      return;
    }

    setState(() {
      _currentIndex = index;
      _isTransitioning = true;
    });

    final step = widget.steps[index];
    final targetContext = step.targetKey.currentContext;

    if (targetContext == null) {
      if (index + 1 < widget.steps.length) {
        await _prepareStep(index + 1);
      } else {
        widget.onDismiss(completed: true);
      }
      return;
    }

    try {
      final scrollable = Scrollable.maybeOf(targetContext);
      if (scrollable != null &&
          axisDirectionToAxis(scrollable.axisDirection) == Axis.vertical) {
        final renderObject = targetContext.findRenderObject();
        if (renderObject != null) {
          await scrollable.position.ensureVisible(
            renderObject,
            alignment: 0.35,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
          );
        }
      }
    } catch (_) {
      // Widget is outside a vertical Scrollable (e.g., header bar)
    }

    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final renderObject = step.targetKey.currentContext?.findRenderObject();
      if (renderObject is RenderBox && renderObject.hasSize) {
        final offset = renderObject.localToGlobal(Offset.zero);
        final rawRect = offset & renderObject.size;
        final inflated = Rect.fromLTRB(
          rawRect.left - step.padding.left,
          rawRect.top - step.padding.top,
          rawRect.right + step.padding.right,
          rawRect.bottom + step.padding.bottom,
        );
        setState(() {
          _targetRect = inflated;
          _isTransitioning = false;
        });
      } else {
        setState(() {
          _isTransitioning = false;
        });
      }
    });
  }

  void _nextStep() {
    if (_isTransitioning) return;
    if (_currentIndex + 1 < widget.steps.length) {
      _prepareStep(_currentIndex + 1);
    } else {
      widget.onDismiss(completed: true);
    }
  }

  void _previousStep() {
    if (_isTransitioning || _currentIndex <= 0) return;
    _prepareStep(_currentIndex - 1);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final safePadding = MediaQuery.paddingOf(context);
    final step = widget.steps[_currentIndex];
    final bool isLastStep = _currentIndex == widget.steps.length - 1;

    final Rect spotlightRect = _targetRect ??
        Rect.fromCenter(
          center: Offset(screenSize.width / 2, screenSize.height / 2),
          width: 0,
          height: 0,
        );

    final double spaceAbove = spotlightRect.top - safePadding.top;
    final double spaceBelow =
        (screenSize.height - safePadding.bottom) - spotlightRect.bottom;
    final bool showBelow = spaceBelow >= 210 || spaceBelow >= spaceAbove;

    const double cardHorizontalMargin = 20;
    const double estimatedCardHeight = 205;

    double cardTop;
    if (showBelow) {
      cardTop = spotlightRect.bottom + 14;
      final maxTop =
          screenSize.height - safePadding.bottom - estimatedCardHeight - 16;
      cardTop = math.min(cardTop, math.max(safePadding.top + 12, maxTop));
    } else {
      cardTop = spotlightRect.top - estimatedCardHeight - 14;
      cardTop = math.max(safePadding.top + 12, cardTop);
    }

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Dimmed backdrop with cutout hole
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _nextStep,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _SpotlightOverlayPainter(
                      targetRect: _targetRect,
                      borderRadius: step.borderRadius,
                      isCircle: step.isCircle,
                      pulseValue: _pulseController.value,
                      ringColor: appColors.white,
                    ),
                  );
                },
              ),
            ),
          ),

          // Tooltip Card
          if (_targetRect != null)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              left: cardHorizontalMargin,
              right: cardHorizontalMargin,
              top: cardTop,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _isTransitioning ? 0.0 : 1.0,
                child: _buildTooltipCard(step, isLastStep),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTooltipCard(AppTourStep step, bool isLastStep) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: appColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step badge + Skip button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: appColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CommonText(
                  "Step ${_currentIndex + 1} of ${widget.steps.length}",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: appColors.primary,
                  ),
                  fontFamily: fontFamilyPlusJakartaSans,
                ),
              ),
              InkWell(
                onTap: () => widget.onDismiss(completed: false),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: CommonText(
                    "Skip Tour",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: appColors.unSelected,
                    ),
                    fontFamily: fontFamilyPlusJakartaSans,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Icon + Title
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: appColors.textFieldBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  step.icon,
                  size: 19,
                  color: appColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonText(
                  step.title,
                  fontFamily: fontPlayfairDisplay,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D1B1A),
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Description
          CommonText(
            step.description,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF534343),
              height: 1.45,
            ),
            fontFamily: fontFamilyPlusJakartaSans,
          ),
          const SizedBox(height: 16),

          // Progress dots + Back / Next buttons
          Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(widget.steps.length, (idx) {
                  final active = idx == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.only(right: 5),
                    width: active ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? appColors.primary
                          : const Color(0xFFDCD3CF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const Spacer(),
              if (_currentIndex > 0) ...[
                InkWell(
                  onTap: _previousStep,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EFEB),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CommonText(
                      "Back",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: appColors.neutral,
                      ),
                      fontFamily: fontFamilyPlusJakartaSans,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              InkWell(
                onTap: _nextStep,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: appColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: appColors.primary.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: CommonText(
                    isLastStep ? "Get Started" : "Next",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    fontFamily: fontFamilyPlusJakartaSans,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotlightOverlayPainter extends CustomPainter {
  final Rect? targetRect;
  final double borderRadius;
  final bool isCircle;
  final double pulseValue;
  final Color ringColor;

  _SpotlightOverlayPainter({
    required this.targetRect,
    required this.borderRadius,
    required this.isCircle,
    required this.pulseValue,
    required this.ringColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fullScreenPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    if (targetRect == null) {
      canvas.drawPath(
        fullScreenPath,
        Paint()..color = Colors.black.withValues(alpha: 0.68),
      );
      return;
    }

    final Path holePath;
    if (isCircle) {
      final diameter = math.max(targetRect!.width, targetRect!.height);
      final circleRect = Rect.fromCenter(
        center: targetRect!.center,
        width: diameter,
        height: diameter,
      );
      holePath = Path()..addOval(circleRect);
    } else {
      holePath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            targetRect!,
            Radius.circular(borderRadius),
          ),
        );
    }

    final combinedPath = Path.combine(
      PathOperation.difference,
      fullScreenPath,
      holePath,
    );

    canvas.drawPath(
      combinedPath,
      Paint()..color = Colors.black.withValues(alpha: 0.70),
    );

    // Subtle pulsing highlight border around target
    final glowStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 + (pulseValue * 1.5)
      ..color = ringColor.withValues(alpha: 0.55 + (pulseValue * 0.35));

    if (isCircle) {
      final diameter =
          math.max(targetRect!.width, targetRect!.height) + (pulseValue * 4);
      final glowRect = Rect.fromCenter(
        center: targetRect!.center,
        width: diameter,
        height: diameter,
      );
      canvas.drawOval(glowRect, glowStroke);
    } else {
      final inflated = targetRect!.inflate(pulseValue * 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(inflated, Radius.circular(borderRadius + 2)),
        glowStroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightOverlayPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isCircle != isCircle ||
        oldDelegate.pulseValue != pulseValue;
  }
}
