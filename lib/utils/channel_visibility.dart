/// Rules for channels the user has hidden from the channel list.
///
/// A hidden channel stays active on the radio: it receives, stores and
/// notifies as before. It is only left out of the list until a message
/// arrives after it was hidden; then it shows again until the user hides it
/// once more. A channel the user chose to keep hidden stays hidden whatever
/// arrives, until the user shows it again.
class ChannelVisibility {
  ChannelVisibility._();

  /// Whether a channel hidden at [hiddenAt] is still hidden, given the local
  /// arrival time of its latest message.
  ///
  /// Arrival time, not the sender's clock, decides: sender clocks can be far
  /// off. A message received in the same millisecond as the hide does not
  /// show the channel again.
  static bool isHidden(
    DateTime? hiddenAt,
    DateTime? latestReceivedAt, {
    bool keep = false,
  }) {
    if (keep) return true;
    if (hiddenAt == null) return false;
    if (latestReceivedAt == null) return true;
    return !latestReceivedAt.isAfter(hiddenAt);
  }

  /// The full manual order after the user dragged the visible channels into
  /// [visibleReordered].
  ///
  /// [fullOrder] is the current order of every channel slot, hidden ones
  /// included. Hidden slots keep their positions; the visible slots fill the
  /// remaining positions in their new order. Slots in [visibleReordered] that
  /// are not in [fullOrder] are appended.
  static List<int> mergeManualOrder(
    List<int> fullOrder,
    List<int> visibleReordered,
  ) {
    final visible = visibleReordered.toSet();
    final queue = visibleReordered
        .where((slot) => fullOrder.contains(slot))
        .iterator;
    final merged = <int>[];
    for (final slot in fullOrder) {
      if (visible.contains(slot)) {
        if (queue.moveNext()) merged.add(queue.current);
      } else {
        merged.add(slot);
      }
    }
    for (final slot in visibleReordered) {
      if (!fullOrder.contains(slot)) merged.add(slot);
    }
    return merged;
  }
}
