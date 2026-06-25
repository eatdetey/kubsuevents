import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/events_repository_impl.dart';
import '../../domain/models/check_in_result.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  final EventsRepositoryImpl _repository = EventsRepositoryImpl();

  bool _isProcessing = false;
  CheckInResult? _lastResult;
  String? _lastError;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    if (capture.barcodes.isEmpty) return;
    final ticketUuid = capture.barcodes.first.rawValue;
    if (ticketUuid == null || ticketUuid.isEmpty) return;
    _processTicket(ticketUuid);
  }

  Future<void> _processTicket(String uuid) async {
    setState(() {
      _isProcessing = true;
      _lastResult = null;
      _lastError = null;
    });
    try {
      final result = await _repository.checkIn(uuid);
      if (!mounted) return;
      setState(() => _lastResult = result);
    } on NotFoundException {
      if (mounted) setState(() => _lastError = 'Билет не найден');
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() => _lastError =
          e.statusCode == 409 ? 'Билет уже использован' : 'Ошибка сервера');
    } on AppException catch (e) {
      if (mounted) setState(() => _lastError = e.message);
    } catch (_) {
      if (mounted) setState(() => _lastError = 'Неизвестная ошибка');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
      // Разрешаем повторное сканирование через 3 секунды.
      _resetTimer?.cancel();
      _resetTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() {
          _lastResult = null;
          _lastError = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Сканирование QR'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Positioned.fill(
            child: CustomPaint(painter: ScanFramePainter()),
          ),
          if (_lastResult != null || _lastError != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _ResultCard(result: _lastResult, error: _lastError),
            ),
        ],
      ),
    );
  }
}

/// Затемнение всего экрана с прозрачным окном 200×200 и белыми уголками.
class ScanFramePainter extends CustomPainter {
  static const double _box = 200;
  static const double _corner = 30;
  static const double _stroke = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCenter(center: center, width: _box, height: _box);

    // Полупрозрачная подложка с вырезом по центру (evenOdd).
    final overlay = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(overlay, Paint()..color = Colors.black.withValues(alpha: 0.55));

    // Уголки.
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = _stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final l = rect.left, t = rect.top, r = rect.right, b = rect.bottom;
    final corners = Path()
      // top-left
      ..moveTo(l, t + _corner)..lineTo(l, t)..lineTo(l + _corner, t)
      // top-right
      ..moveTo(r - _corner, t)..lineTo(r, t)..lineTo(r, t + _corner)
      // bottom-right
      ..moveTo(r, b - _corner)..lineTo(r, b)..lineTo(r - _corner, b)
      // bottom-left
      ..moveTo(l + _corner, b)..lineTo(l, b)..lineTo(l, b - _corner);
    canvas.drawPath(corners, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Карточка результата проверки билета (выезжает снизу).
class _ResultCard extends StatelessWidget {
  const _ResultCard({this.result, this.error});

  final CheckInResult? result;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final isSuccess = result != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 160),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSuccess
                      ? const Color(0xFFD1FAE5)
                      : const Color(0xFFFEE2E2),
                ),
                child: Icon(
                  isSuccess ? Icons.check : Icons.close,
                  color: isSuccess
                      ? const Color(0xFF065F46)
                      : const Color(0xFF991B1B),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: isSuccess
                      ? [
                          const Text(
                            'Вход разрешён',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF065F46),
                            ),
                          ),
                          Text(
                            result!.attendeeUsername,
                            style: AppTextStyles.bodyLarge
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(result!.eventTitle,
                              style: AppTextStyles.bodySmall),
                        ]
                      : [
                          const Text(
                            'Ошибка',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF991B1B),
                            ),
                          ),
                          Text(error ?? '', style: AppTextStyles.bodySmall),
                        ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Сканирование продолжится через 3 сек...',
            style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
