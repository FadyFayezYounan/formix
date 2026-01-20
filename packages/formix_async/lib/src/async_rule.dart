import 'async_formix.dart';

/// A single async validation rule.
abstract class AsyncRule<T, E> extends AsyncFormix<T, E> {
  /// Creates an [AsyncRule] instance.
  const AsyncRule();
}
