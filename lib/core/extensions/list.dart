
/// DO NOT USE FOR COMPLEX COMPARISON
extension ListUtils<T> on List<T> {
  bool differentFrom(List<T>? other) {
    if (other == null || length != other.length) return true;

    for (int i = 0; i < length; i++) {
      if (this[i] != other[i]) return true;
    }

    return false;
  }

  bool theSameWith(List<T>? other) => !differentFrom(other);
}
