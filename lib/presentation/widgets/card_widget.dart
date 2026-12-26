import 'package:flutter/material.dart' hide Card;
import 'dart:math' as math;
import '../../data/models/card.dart';

class CardWidget extends StatelessWidget {
  const CardWidget({
    super.key,
    required this.card,
    this.onTap,
    this.selected = false,
    this.width = 56,
    this.height = 82,
  });

  final Card card;
  final VoidCallback? onTap;
  final bool selected;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final mainColor = card.isJoker
        ? Colors.purple
        : (card.isRed ? Colors.red.shade700 : Colors.black87);

    final isFace = card.isJoker ||
        card.rank == Rank.jack ||
        card.rank == Rank.queen ||
        card.rank == Rank.king;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? Colors.yellow : Colors.black26,
            width: selected ? 3.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 3,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(
            children: [
              // Основное содержимое карты
              if (isFace)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _FaceCardPainter(
                      rank: card.rank,
                      isJoker: card.isJoker,
                      mainColor: mainColor,
                    ),
                  ),
                )
              else
                Center(
                  child: Text(
                    card.suitSymbol,
                    style: TextStyle(
                      fontSize: width * 0.45,
                      color: mainColor,
                    ),
                  ),
                ),

              // Верхний левый угол: ранг
              Positioned(
                left: 3,
                top: 2,
                child: Text(
                  card.isJoker ? '★' : card.rankSymbol,
                  style: TextStyle(
                    fontSize: width * 0.22,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                  ),
                ),
              ),

              // Нижний правый угол: масть или метка джокера
              Positioned(
                right: 3,
                bottom: 2,
                child: Text(
                  card.isJoker ? '🃏' : card.suitSymbol,
                  style: TextStyle(
                    fontSize: width * 0.22,
                    color: mainColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Рисует портреты/иллюстрации для J, Q, K и Джокера.
class _FaceCardPainter extends CustomPainter {
  _FaceCardPainter({
    required this.rank,
    required this.isJoker,
    required this.mainColor,
  });

  final Rank? rank;
  final bool isJoker;
  final Color mainColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;

    // Фоновая рамка
    final bgPaint = Paint()
      ..color = isJoker
          ? const Color(0xFFFFF3E0)
          : const Color(0xFFFFF8E1);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    final framePaint = Paint()
      ..color = mainColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, h * 0.1, w * 0.76, h * 0.8),
      framePaint,
    );

    if (isJoker) {
      _drawJoker(canvas, w, h, centerX);
    } else if (rank == Rank.jack) {
      _drawJack(canvas, w, h, centerX);
    } else if (rank == Rank.queen) {
      _drawQueen(canvas, w, h, centerX);
    } else if (rank == Rank.king) {
      _drawKing(canvas, w, h, centerX);
    }
  }

  void _drawFaceBase(Canvas canvas, double cx, double cy, double r, Color skin) {
    final facePaint = Paint()..color = skin;
    canvas.drawCircle(Offset(cx, cy), r, facePaint);
    // Глаза
    final eyePaint = Paint()..color = Colors.black87;
    canvas.drawCircle(Offset(cx - r * 0.35, cy - r * 0.1), r * 0.08, eyePaint);
    canvas.drawCircle(Offset(cx + r * 0.35, cy - r * 0.1), r * 0.08, eyePaint);
    // Рот
    final mouthPaint = Paint()
      ..color = Colors.red.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.15), width: r * 0.7, height: r * 0.5),
      0.1,
      math.pi - 0.2,
      false,
      mouthPaint,
    );
  }

  void _drawCrown(Canvas canvas, double cx, double y, double w, Color color) {
    final p = Path();
    p.moveTo(cx - w * 0.5, y);
    p.lineTo(cx - w * 0.55, y - w * 0.35);
    p.lineTo(cx - w * 0.2, y - w * 0.15);
    p.lineTo(cx, y - w * 0.45);
    p.lineTo(cx + w * 0.2, y - w * 0.15);
    p.lineTo(cx + w * 0.55, y - w * 0.35);
    p.lineTo(cx + w * 0.5, y);
    p.close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.amber.shade900
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawJack(Canvas canvas, Size size, double cx) {
    final w = size.width;
    final h = size.height;
    final color = Colors.blue.shade800;

    // Плечи/камзол
    final bodyPaint = Paint()..color = color.withOpacity(0.85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.25, h * 0.58, w * 0.5, h * 0.28),
        const Radius.circular(6),
      ),
      bodyPaint,
    );

    // Голова
    _drawFaceBase(canvas, cx, h * 0.42, w * 0.17, const Color(0xFFFFE0B2));

    // Шляпа с пером
    final hatPaint = Paint()..color = color;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.32), width: w * 0.52, height: h * 0.22),
      math.pi,
      math.pi,
      true,
      hatPaint,
    );
    // Перо
    final featherPaint = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawLine(
      Offset(cx + w * 0.22, h * 0.28),
      Offset(cx + w * 0.38, h * 0.16),
      featherPaint,
    );
  }

  void _drawQueen(Canvas canvas, Size size, double cx) {
    final w = size.width;
    final h = size.height;
    final color = Colors.pink.shade700;

    // Платье
    final dressPaint = Paint()..color = color.withOpacity(0.75);
    final dress = Path()
      ..moveTo(cx - w * 0.22, h * 0.6)
      ..lineTo(cx + w * 0.22, h * 0.6)
      ..lineTo(cx + w * 0.32, h * 0.85)
      ..lineTo(cx - w * 0.32, h * 0.85)
      ..close();
    canvas.drawPath(dress, dressPaint);

    // Волосы сзади
    final hairPaint = Paint()..color = Colors.brown.shade400;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.42), width: w * 0.44, height: h * 0.34),
      hairPaint,
    );

    // Голова
    _drawFaceBase(canvas, cx, h * 0.42, w * 0.16, const Color(0xFFFFE0B2));

    // Корона/тиара
    _drawCrown(canvas, cx, h * 0.33, w * 0.36, Colors.amber.shade300);

    // Ожерелье
    final neckPaint = Paint()..color = Colors.amber;
    canvas.drawCircle(Offset(cx, h * 0.6), w * 0.04, neckPaint);
  }

  void _drawKing(Canvas canvas, Size size, double cx) {
    final w = size.width;
    final h = size.height;
    final color = Colors.red.shade800;

    // Королевская мантия
    final robePaint = Paint()..color = color.withOpacity(0.85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.58, w * 0.56, h * 0.28),
        const Radius.circular(6),
      ),
      robePaint,
    );

    // Голова
    _drawFaceBase(canvas, cx, h * 0.42, w * 0.17, const Color(0xFFFFE0B2));

    // Борода
    final beardPaint = Paint()..color = Colors.white;
    final beard = Path()
      ..moveTo(cx - w * 0.16, h * 0.45)
      ..quadraticBezierTo(cx, h * 0.66, cx + w * 0.16, h * 0.45)
      ..close();
    canvas.drawPath(beard, beardPaint);

    // Корона
    _drawCrown(canvas, cx, h * 0.32, w * 0.42, Colors.amber.shade600);

    // Скипетр
    final scepterPaint = Paint()
      ..color = Colors.amber.shade700
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(cx + w * 0.32, h * 0.6),
      Offset(cx + w * 0.34, h * 0.82),
      scepterPaint,
    );
    canvas.drawCircle(Offset(cx + w * 0.32, h * 0.58), w * 0.04,
        Paint()..color = Colors.redAccent);
  }

  void _drawJoker(Canvas canvas, Size size, double cx) {
    final w = size.width;
    final h = size.height;

    // Колпак шута (три рога)
    final leftRog = Path()
      ..moveTo(cx - w * 0.15, h * 0.38)
      ..lineTo(cx - w * 0.48, h * 0.18)
      ..lineTo(cx - w * 0.22, h * 0.46)
      ..close();
    canvas.drawPath(leftRog, Paint()..color = Colors.redAccent);

    final midRog = Path()
      ..moveTo(cx - w * 0.12, h * 0.36)
      ..lineTo(cx, h * 0.1)
      ..lineTo(cx + w * 0.12, h * 0.36)
      ..close();
    canvas.drawPath(midRog, Paint()..color = Colors.blueAccent);

    final rightRog = Path()
      ..moveTo(cx + w * 0.15, h * 0.38)
      ..lineTo(cx + w * 0.48, h * 0.18)
      ..lineTo(cx + w * 0.22, h * 0.46)
      ..close();
    canvas.drawPath(rightRog, Paint()..color = Colors.amber);

    // Бубоны на рогах
    final bellPaint = Paint()..color = Colors.amber.shade700;
    canvas.drawCircle(Offset(cx - w * 0.48, h * 0.18), w * 0.05, bellPaint);
    canvas.drawCircle(Offset(cx, h * 0.1), w * 0.05, bellPaint);
    canvas.drawCircle(Offset(cx + w * 0.48, h * 0.18), w * 0.05, bellPaint);

    // Лицо-маска
    final maskPaint = Paint()..color = Colors.white;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.48), width: w * 0.42, height: h * 0.28),
      maskPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.48), width: w * 0.42, height: h * 0.28),
      Paint()
        ..color = Colors.purple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Глаза и улыбка шута
    final eyePaint = Paint()..color = Colors.purple;
    canvas.drawCircle(Offset(cx - w * 0.09, h * 0.45), w * 0.03, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.09, h * 0.45), w * 0.03, eyePaint);

    final smilePaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.5), width: w * 0.2, height: h * 0.12),
      0.1,
      math.pi - 0.2,
      false,
      smilePaint,
    );

    // Воротник с ромбами
    final collarPaint = Paint()..color = Colors.purple.shade300;
    final collar = Path()
      ..moveTo(cx - w * 0.28, h * 0.7)
      ..lineTo(cx, h * 0.62)
      ..lineTo(cx + w * 0.28, h * 0.7)
      ..lineTo(cx, h * 0.82)
      ..close();
    canvas.drawPath(collar, collarPaint);
  }

  @override
  bool shouldRepaint(covariant _FaceCardPainter oldDelegate) =>
      oldDelegate.rank != rank ||
      oldDelegate.isJoker != isJoker ||
      oldDelegate.mainColor != mainColor;
}
