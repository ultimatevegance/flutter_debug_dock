import 'dart:collection';

/// A fixed-capacity circular buffer with O(1) insertion and eviction.
class RingBuffer<T> {
  /// Creates a [RingBuffer] holding at most [capacity] items.
  RingBuffer(this.capacity) {
    if (capacity < 1) throw RangeError.range(capacity, 1, null, 'capacity');
  }

  /// Maximum number of entries retained before oldest entries are evicted.
  final int capacity;
  final ListQueue<T> _queue = ListQueue<T>();

  /// Number of items currently stored.
  int get length => _queue.length;

  /// Whether the buffer contains no items.
  bool get isEmpty => _queue.isEmpty;

  /// Whether the buffer contains at least one item.
  bool get isNotEmpty => _queue.isNotEmpty;

  /// Appends [item], evicting the oldest element when at full [capacity].
  void add(T item) {
    if (_queue.length >= capacity) {
      _queue.removeFirst();
    }
    _queue.addLast(item);
  }

  /// Removes all buffered entries.
  void clear() {
    _queue.clear();
  }

  /// Returns items in chronological order (oldest first).
  List<T> toList({bool growable = false}) => _queue.toList(growable: growable);

  /// Returns items in reverse chronological order (newest first).
  List<T> get reversedList => _queue.toList(growable: false).reversed.toList();

  /// Iterates over items in chronological order.
  Iterable<T> get values => _queue;
}
