import 'package:eco_ushuaia/features/calendar/presentation/widgets/line_divider.dart';
import 'package:flutter/material.dart';

class FloatingDropdown extends StatelessWidget {
  const FloatingDropdown({
    super.key,
    required this.buttonBuilder,
    required this.menuBuilder,
  });

  final Widget Function(VoidCallback toggle) buttonBuilder;
  final WidgetBuilder menuBuilder;

  static const _pointerHeight = 8.0;
  static const _surfaceColor = Colors.white;
  static const _menuShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(22)),
  );

  @override
  Widget build(BuildContext context) {
    final anchor = LayerLink();
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return MenuAnchor(
      animated: true,
      consumeOutsideTap: true,
      crossAxisUnconstrained: false,
      style: MenuStyle(
        alignment: AlignmentDirectional.bottomStart,
        maximumSize: WidgetStatePropertyAll(
          Size(double.infinity, maxHeight),
        ),

        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(5),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      ),
      builder: (context, controller, _) => CompositedTransformTarget(
        link: anchor,
        child: buttonBuilder(
          () => controller.isOpen ? controller.close() : controller.open(),
        ),
      ),
      menuChildren: [
        Stack(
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
                    child: Builder(builder: menuBuilder),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: IgnorePointer(
                child: CompositedTransformFollower(
                  link: anchor,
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
        ),
      ],
    );
  }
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
  });

  final Widget header;
  final Widget body;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    return SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: padding, child: header),
          lineDivider(),
          Padding(padding: padding, child: body),
          lineDivider(),
          Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: footer),
        ],
      ),
    );
  }
}
