import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/raffle_item.dart';
import '../providers/raffle_provider.dart';

class SpinningWheel extends ConsumerStatefulWidget {
  const SpinningWheel({super.key});

  @override
  ConsumerState<SpinningWheel> createState() => _SpinningWheelState();
}

class _SpinningWheelState extends ConsumerState<SpinningWheel>
    with TickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  RaffleItem? _preSelectedItem;
  double _targetRotation = 0.0;
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _spinAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.decelerate,
    ));
    
    _spinController.addStatusListener(_onSpinStatusChanged);
    
    // Initialize with a default target rotation
    _targetRotation = 0.0;
  }

  @override
  void dispose() {
    _spinController.removeStatusListener(_onSpinStatusChanged);
    _spinController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onSpinStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (_preSelectedItem != null) {
        ref.read(raffleProvider.notifier).stopSpin(_preSelectedItem!, _targetRotation);
        _preSelectedItem = null;
      }
      // Stop the spinning sound
      _audioPlayer.stop();
    }
  }
  
  Future<void> _playSpinSound() async {
    try {
      // Set loop mode before playing for continuous drum roll
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      
      // Try to play drum roll from assets first
      try {
        await _audioPlayer.play(AssetSource('sounds/drum-roll-sound-effect-278576.mp3'), volume: 0.7);
        debugPrint('Playing drum roll from assets');
        return;
      } catch (e) {
        debugPrint('Asset sound not found, trying online sources: $e');
      }
      
      // Fallback: Use reliable drum roll sound URLs
      // Try multiple sources for better reliability
      final drumRollSources = [
        'https://assets.mixkit.co/sfx/download/mixkit-drum-roll-477.mp3',
        'https://www.soundjay.com/misc/sounds/drum-roll-01.wav',
        'https://freesound.org/data/previews/316/316847_5123456-lq.mp3',
      ];
      
      for (final url in drumRollSources) {
        try {
          await _audioPlayer.play(UrlSource(url), volume: 0.6);
          debugPrint('Playing drum roll from: $url');
          return;
        } catch (e) {
          debugPrint('Failed to play from $url: $e');
          continue;
        }
      }
      
      // If all URLs fail, log the error
      debugPrint('All drum roll sources failed. Please add assets/sounds/drumroll.mp3');
      
    } catch (e) {
      debugPrint('Sound initialization error: $e');
    }
  }

  void _startSpin() {
    final raffleState = ref.read(raffleProvider);
    if (raffleState.items.isEmpty) return;
    
    // First, randomly select an item
    final random = math.Random();
    _preSelectedItem = raffleState.items[random.nextInt(raffleState.items.length)];
    
    // Calculate the target rotation to land on the selected item
    final itemAngle = 2 * math.pi / raffleState.items.length;
    final selectedIndex = raffleState.items.indexOf(_preSelectedItem!);
    
    // Calculate the angle where the selected item should be (pointing to 12 o'clock)
    // We want the selected item to be at the top when the wheel stops
    final targetAngle = -selectedIndex * itemAngle;
    
    // Add multiple full rotations for visual effect (5-8 full rotations)
    final baseRotations = 5 + random.nextInt(4); // 5 to 8 rotations
    _targetRotation = baseRotations * 2 * math.pi + targetAngle;
    
    ref.read(raffleProvider.notifier).startSpin();
    _spinController.reset();
    _spinController.forward();
    
    // Play spinning sound
    _playSpinSound();
  }

  @override
  Widget build(BuildContext context) {
    final raffleState = ref.watch(raffleProvider);
    final items = raffleState.items;
    
    if (items.isEmpty) {
      return Container(
        width: 650,
        height: 650,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[300],
          border: Border.all(color: Colors.grey, width: 3),
        ),
        child: const Center(
          child: Text(
            'Add items to start spinning!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Fixed-height winner area to prevent layout shift
        Container(
          height: 56,
          alignment: Alignment.center,
          decoration: raffleState.selectedItem == null
              ? null
              : BoxDecoration(
                  color: raffleState.selectedItem!.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: raffleState.selectedItem!.color,
                    width: 2,
                  ),
                ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: raffleState.selectedItem == null
              ? const SizedBox.shrink()
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'You won: ${raffleState.selectedItem!.emoji} ${raffleState.selectedItem!.name}',
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: raffleState.selectedItem!.color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('🎉', style: TextStyle(fontSize: 20)),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        
        Stack(
          alignment: Alignment.center,
          children: [
            // Wheel
            AnimatedBuilder(
              animation: _spinAnimation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _spinAnimation.value * _targetRotation,
                  child: CustomPaint(
                    size: const Size(650, 650),
                    painter: WheelPainter(items: items),
                  ),
                );
              },
            ),
            
            // Pointer
            Positioned(
              top: 0,
              child: Container(
                width: 0,
                height: 0,
                decoration: const BoxDecoration(
                  color: Colors.red,
                ),
                child: CustomPaint(
                  size: const Size(43, 65),
                  painter: PointerPainter(),
                ),
              ),
            ),
            
            // Center circle
            Container(
              width: 87,
              height: 87,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Colors.grey, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 30),
        
        // Spin button
        ElevatedButton(
          onPressed: raffleState.isSpinning ? null : _startSpin,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: raffleState.isSpinning
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  'SPIN!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }
}

class WheelPainter extends CustomPainter {
  final List<RaffleItem> items;

  WheelPainter({required this.items});

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;
    final sweepAngle = 2 * math.pi / items.length;

    // Draw wheel segments
    for (int i = 0; i < items.length; i++) {
      final startAngle = i * sweepAngle - math.pi / 2;
      final item = items[i];

      // Draw segment
      final segmentPaint = Paint()
        ..color = item.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        segmentPaint,
      );

      // Draw segment border
      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      // Draw item text
      final textAngle = startAngle + sweepAngle / 2;
      final textOffset = Offset(
        center.dx + (radius * 0.7) * math.cos(textAngle),
        center.dy + (radius * 0.7) * math.sin(textAngle),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: item.emoji,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();
      // Position emoji higher up
      textPainter.paint(
        canvas,
        Offset(
          textOffset.dx - textPainter.width / 2,
          textOffset.dy - textPainter.height / 2 - 20,
        ),
      );

      // Draw item name
      final namePainter = TextPainter(
        text: TextSpan(
          text: item.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      namePainter.layout();
      // Position text lower down with more spacing
      namePainter.paint(
        canvas,
        Offset(
          textOffset.dx - namePainter.width / 2,
          textOffset.dy + 30 - namePainter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Add border
    final borderPaint = Paint()
      ..color = Colors.red[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
