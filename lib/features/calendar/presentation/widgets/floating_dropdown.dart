import 'package:eco_ushuaia/features/calendar/presentation/widgets/line_divider.dart';
import 'package:flutter/material.dart';

class FloatingDropdown extends StatefulWidget {
  const FloatingDropdown({
    super.key,
    required this.buttonBuilder,
    required this.menuBuilder,
  });

  final Widget Function(VoidCallback toggle) buttonBuilder;
  final WidgetBuilder menuBuilder;

  @override
  State<FloatingDropdown> createState() => _FloatingDropdownState();
}

class _FloatingDropdownState extends State<FloatingDropdown>
    with SingleTickerProviderStateMixin {
  final _controller = MenuController();
  final _anchor = LayerLink();
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    reverseDuration: const Duration(milliseconds: 350),
  );
  late final _height = CurvedAnimation(
    parent: _animation,
    curve: const Cubic(.3, 0, 0, 1),
    reverseCurve: Curves.easeInOutCubic,
  );
  late final _opacity = CurvedAnimation(
    parent: _animation,
    curve: const Interval(0, 0.1),
    reverseCurve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _height.dispose();
    _opacity.dispose();
    _animation.dispose();
    super.dispose();
  }

  Future<void> _close(VoidCallback hideOverlay) async {
    if (_animation.status == AnimationStatus.reverse) return;
    try {
      await _animation.reverse().orCancel;
      hideOverlay();
    } on TickerCanceled {
      // Disposing the widget also removes its overlay.
    }
  }

  static const _pointerHeight = 8.0;
  static const _surfaceColor = Colors.white;
  static const _menuShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(22)),
  );

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return RawMenuAnchor(
      controller: _controller,
      useRootOverlay: true,
      consumeOutsideTaps: true,
      onOpenRequested: (_, showOverlay) {
        showOverlay();
        _animation.forward();
      },
      onCloseRequested: _close,
      builder: (context, controller, _) => CompositedTransformTarget(
        link: _anchor,
        child: widget.buttonBuilder(
          () => controller.isOpen ? controller.close() : controller.open(),
        ),
      ),
      overlayBuilder: (context, info) => SizedBox.fromSize(
        size: info.overlaySize,
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) => Stack(
            children: [
              Positioned.fill(
                child: FadeTransition(
                  opacity: _height,
                  child: ModalBarrier(
                    color: const Color(0x33000000),
                    onDismiss: _controller.close,
                  ),
                ),
              ),
              CustomSingleChildLayout(
                delegate: _DropdownLayout(
                  anchor: info.anchorRect,
                  mediaQuery: MediaQuery.of(context),
                  textDirection: Directionality.of(context),
                ),
                child: TapRegion(
                  groupId: info.tapRegionGroupId,
                  onTapOutside: (_) => _controller.close(),
                  child: IgnorePointer(
                    ignoring: _animation.status == AnimationStatus.reverse,
                    child: Actions(
                      actions: {
                        DismissIntent: CallbackAction<DismissIntent>(
                          onInvoke: (_) {
                            _controller.close();
                            return null;
                          },
                        ),
                      },
                      child: FocusScope(
                        autofocus: true,
                        child: FadeTransition(
                          opacity: _opacity,
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.topCenter,
                              widthFactor: 1,
                              heightFactor: _height.value,
                              child: child,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: _buildMenu(maxHeight),
          ),
        ),
      ),
    );
  }

  Widget _buildMenu(double maxHeight) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _pointerHeight),
          child: Material(
            color: _surfaceColor,
            shape: _menuShape,
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxHeight - _pointerHeight,
              ),
              child: SingleChildScrollView(
                primary: false,
                child: Builder(builder: widget.menuBuilder),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          child: IgnorePointer(
            child: CompositedTransformFollower(
              link: _anchor,
              targetAnchor: Alignment.bottomCenter,
              followerAnchor: Alignment.topCenter,
              showWhenUnlinked: false,
              child: const ClipPath(
                clipper: _DropdownPointerClipper(),
                child: SizedBox(
                  width: 16,
                  height: _pointerHeight,
                  child: ColoredBox(color: _surfaceColor),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownLayout extends SingleChildLayoutDelegate {
  const _DropdownLayout({
    required this.anchor,
    required this.mediaQuery,
    required this.textDirection,
  });

  final Rect anchor;
  final MediaQueryData mediaQuery;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        constraints.biggest,
      ).deflate(const EdgeInsets.all(8));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final available = mediaQuery.padding.deflateRect(
      mediaQuery.viewInsets.deflateRect(Offset.zero & size),
    );
    final desiredX = textDirection == TextDirection.rtl
        ? anchor.right - childSize.width
        : anchor.left;
    final x = desiredX.clamp(
      available.left,
      (available.right - childSize.width).clamp(
        available.left,
        available.right,
      ),
    );
    var y = anchor.bottom;
    if (y + childSize.height > available.bottom) {
      y = anchor.top - childSize.height;
      if (y < available.top) y = available.bottom - childSize.height;
    }
    return Offset(x, y.clamp(available.top, available.bottom));
  }

  @override
  bool shouldRelayout(_DropdownLayout oldDelegate) =>
      anchor != oldDelegate.anchor ||
      mediaQuery != oldDelegate.mediaQuery ||
      textDirection != oldDelegate.textDirection;
}

class _DropdownPointerClipper extends CustomClipper<Path> {
  const _DropdownPointerClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_DropdownPointerClipper oldClipper) => false;
}

class FloatingDropdownContent extends StatelessWidget {
  const FloatingDropdownContent({
    super.key,
    required this.header,
    required this.body,
    required this.footer,
    this.headerVerticalPadding = 12,
  });

  final Widget header;
  final Widget body;
  final Widget footer;
  final double headerVerticalPadding;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    return SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: headerVerticalPadding),
            child: header,
          ),
          lineDivider(),
          Padding(padding: padding, child: body),
          lineDivider(),
          Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: footer),
        ],
      ),
    );
  }
}
