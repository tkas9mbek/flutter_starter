class EventBus {
  void on<T>(void Function(T event) handler) {}
}

// Good: `on<T>` outside a Bloc is not an event handler.
class OrderLogger extends EventBus {
  OrderLogger() {
    on<String>((event) {
      final text = event.trim();
      text.isEmpty;
    });
  }
}
