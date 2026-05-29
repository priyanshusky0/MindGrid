/// Minimal binary-heap based priority queue used by A*.
///
/// Dart's core library doesn't ship a heap, and `collection`'s `HeapPriorityQueue`
/// would otherwise be the obvious choice — but rolling our own keeps the
/// dependency surface minimal and lets the educational mode reference the
/// implementation directly when explaining how A* works.
///
/// Lower priority values are popped first (a min-heap).
class PriorityQueue<T> {
  PriorityQueue(this._priority);

  final int Function(T) _priority;
  final List<T> _heap = [];

  int get length => _heap.length;
  bool get isEmpty => _heap.isEmpty;
  bool get isNotEmpty => _heap.isNotEmpty;

  void add(T value) {
    _heap.add(value);
    _siftUp(_heap.length - 1);
  }

  T removeFirst() {
    final top = _heap.first;
    final last = _heap.removeLast();
    if (_heap.isNotEmpty) {
      _heap[0] = last;
      _siftDown(0);
    }
    return top;
  }

  void _siftUp(int i) {
    final v = _heap[i];
    final p = _priority(v);
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (_priority(_heap[parent]) <= p) break;
      _heap[i] = _heap[parent];
      i = parent;
    }
    _heap[i] = v;
  }

  void _siftDown(int i) {
    final n = _heap.length;
    final v = _heap[i];
    final p = _priority(v);
    while (true) {
      final left = (i << 1) + 1;
      if (left >= n) break;
      final right = left + 1;
      var best = left;
      if (right < n && _priority(_heap[right]) < _priority(_heap[left])) {
        best = right;
      }
      if (_priority(_heap[best]) >= p) break;
      _heap[i] = _heap[best];
      i = best;
    }
    _heap[i] = v;
  }
}
