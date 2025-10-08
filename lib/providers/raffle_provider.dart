import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/raffle_item.dart';

// State for the raffle wheel
class RaffleState {
  final List<RaffleItem> items;
  final bool isSpinning;
  final RaffleItem? selectedItem;
  final double currentRotation;

  const RaffleState({
    this.items = const [],
    this.isSpinning = false,
    this.selectedItem,
    this.currentRotation = 0.0,
  });

  RaffleState copyWith({
    List<RaffleItem>? items,
    bool? isSpinning,
    RaffleItem? selectedItem,
    double? currentRotation,
  }) {
    return RaffleState(
      items: items ?? this.items,
      isSpinning: isSpinning ?? this.isSpinning,
      selectedItem: selectedItem ?? this.selectedItem,
      currentRotation: currentRotation ?? this.currentRotation,
    );
  }
}

// Raffle state notifier
class RaffleNotifier extends StateNotifier<RaffleState> {
  RaffleNotifier() : super(const RaffleState()) {
    // Initialize with default items
    _initializeWithDefaultItems();
  }

  void _initializeWithDefaultItems() {
    state = state.copyWith(items: DefaultRaffleItems.items);
  }

  void addItem(RaffleItem item) {
    state = state.copyWith(items: [...state.items, item]);
  }

  void removeItem(String itemId) {
    state = state.copyWith(
      items: state.items.where((item) => item.id != itemId).toList(),
    );
  }

  void clearItems() {
    state = state.copyWith(items: []);
  }

  void resetToDefaults() {
    _initializeWithDefaultItems();
    state = state.copyWith(
      isSpinning: false,
      selectedItem: null,
      currentRotation: 0.0,
    );
  }

  void startSpin() {
    if (state.items.isEmpty) return;
    
    state = state.copyWith(
      isSpinning: true,
      selectedItem: null,
    );
  }

  void stopSpin(RaffleItem selectedItem, double finalRotation) {
    state = state.copyWith(
      isSpinning: false,
      selectedItem: selectedItem,
      currentRotation: finalRotation,
    );
  }

  void resetSpin() {
    state = state.copyWith(
      isSpinning: false,
      selectedItem: null,
      currentRotation: 0.0,
    );
  }
}

// Provider for raffle state
final raffleProvider = StateNotifierProvider<RaffleNotifier, RaffleState>(
  (ref) => RaffleNotifier(),
);
