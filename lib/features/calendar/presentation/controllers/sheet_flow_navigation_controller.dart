class SheetFlowNavigationController<T> {
  final List<T> _stack = [];

  T? get current => _stack.isEmpty ? null : _stack.last;

  void resetTo(T destination) {
    _stack
      ..clear()
      ..add(destination);
  }

  void push(T destination) {
    if (current != destination) _stack.add(destination);
  }

  T? pop() {
    if (_stack.isNotEmpty) _stack.removeLast();
    return current;
  }

  void clear() => _stack.clear();
}
