import 'package:flutter/material.dart' hide Card;
import '../../data/models/card.dart';

class CardWidget extends StatelessWidget {
  const CardWidget({
    super.key,
    required this.card,
    this.onTap,
    this.selected = false,
  });

  final Card card;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = card.isJoker
        ? Colors.purple
        : (card.isRed ? Colors.red : Colors.black);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? Colors.yellow : Colors.black26,
            width: selected ? 4 : 1,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Text(
                  card.rankSymbol,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ),
            Text(card.suitSymbol,
                style: TextStyle(fontSize: 22, color: color)),
            Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Text(
                  card.rankSymbol,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
