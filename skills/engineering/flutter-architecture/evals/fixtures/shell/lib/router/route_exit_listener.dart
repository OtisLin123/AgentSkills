import 'package:flutter/widgets.dart';

/// Calls [onExit] once the route holding [child] has fully left: after its
/// exit transition (pop animation, iOS swipe), when the content is disposed.
///
/// A shell Page wraps its narrow detail route in this, so clearing the detail
/// module waits until the leaving page is off screen (R-NAV-2).
class RouteExitListener extends StatefulWidget {
  const RouteExitListener({
    super.key,
    required this.onExit,
    required this.child,
  });

  final VoidCallback onExit;
  final Widget child;

  @override
  State<RouteExitListener> createState() => _RouteExitListenerState();
}

class _RouteExitListenerState extends State<RouteExitListener> {
  @override
  void dispose() {
    widget.onExit();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
