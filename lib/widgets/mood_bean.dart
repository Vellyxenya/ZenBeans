import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MoodBean extends StatelessWidget {
  final int moodLevel;
  final bool isSelected;
  final double size;
  final int? dateNumber; // Used for the calendar

  const MoodBean({
    super.key,
    required this.moodLevel,
    this.isSelected = false,
    this.size = 50.0,
    this.dateNumber,
  });

  @override
  Widget build(BuildContext context) {
    Color beanColor;
    switch (moodLevel) {
      case 1:
        beanColor = const Color(0xFFFF9E9E); // Sad
        break;
      case 2:
        beanColor = const Color(0xFFFFC085); // Bad
        break;
      case 3:
        beanColor = const Color(0xFFFDE173); // Meh
        break;
      case 4:
        beanColor = const Color(0xFFB1E192); // Good
        break;
      case 5:
        beanColor = const Color(0xFF90D4F7); // Awesome
        break;
      default:
        beanColor = Colors.grey.shade300; // Empty / No mood yet
    }

    Widget bean = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: moodLevel == 0 ? Colors.white : null,
        gradient: moodLevel > 0
            ? LinearGradient(
                colors: [beanColor.withOpacity(0.7), beanColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        shape: BoxShape.circle,
        border: Border.all(color: moodLevel > 0 ? Colors.white.withOpacity(0.6) : Colors.grey.shade300, width: 2),
        boxShadow: isSelected
            ? [
                BoxShadow(color: beanColor.withOpacity(0.6), blurRadius: 16, spreadRadius: 2, offset: const Offset(0, 6)),
              ]
            : (moodLevel > 0 ? [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 3)),
              ] : null),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (moodLevel > 0)
            CustomPaint(
              size: Size(size * 0.55, size * 0.55),
              painter: FacePainter(moodLevel: moodLevel),
            ),
          if (dateNumber != null)
            Positioned(
              bottom: size * 0.1,
              child: Text(
                dateNumber.toString(),
                style: TextStyle(
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.w900,
                  color: moodLevel == 0 ? Colors.grey.shade400 : Colors.white.withOpacity(0.7),
                ),
              ),
            ),
        ],
      ),
    );

    if (isSelected) {
      bean = bean.animate().scale(begin: const Offset(0.8, 0.8), end: const Offset(1.0, 1.0), duration: 200.ms, curve: Curves.easeOutBack);
    }

    return bean;
  }
}

class FacePainter extends CustomPainter {
  final int moodLevel;
  FacePainter({required this.moodLevel});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withOpacity(0.35)
      ..style = PaintingStyle.fill;

    final eyeCenterY = size.height * 0.4;
    final eyeLeftX = size.width * 0.25;
    final eyeRightX = size.width * 0.75;
    final eyeRadius = size.width * 0.1;

    if (moodLevel == 1) {
      // Sad: Drooping eyes and frowning mouth
      canvas.drawLine(Offset(eyeLeftX - eyeRadius, eyeCenterY - eyeRadius*0.5), Offset(eyeLeftX + eyeRadius, eyeCenterY + eyeRadius * 0.5), paint);
      canvas.drawLine(Offset(eyeRightX + eyeRadius, eyeCenterY - eyeRadius*0.5), Offset(eyeRightX - eyeRadius, eyeCenterY + eyeRadius * 0.5), paint);
      
      final path = Path();
      path.moveTo(size.width * 0.35, size.height * 0.8);
      path.quadraticBezierTo(size.width * 0.5, size.height * 0.65, size.width * 0.65, size.height * 0.8);
      canvas.drawPath(path, paint);
      
      final tearPaint = Paint()..color = Colors.blue.shade400.withOpacity(0.8)..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(eyeLeftX, eyeCenterY + size.height * 0.25), eyeRadius * 0.8, tearPaint);
    } 
    else if (moodLevel == 2) {
      // Bad: Flat eyes, flat mouth
      canvas.drawLine(Offset(eyeLeftX - eyeRadius, eyeCenterY), Offset(eyeLeftX + eyeRadius, eyeCenterY), paint);
      canvas.drawLine(Offset(eyeRightX - eyeRadius, eyeCenterY), Offset(eyeRightX + eyeRadius, eyeCenterY), paint);
      canvas.drawLine(Offset(size.width * 0.35, size.height * 0.75), Offset(size.width * 0.65, size.height * 0.75), paint);
    }
    else if (moodLevel == 3) {
      // Meh: Dot eyes, flat small mouth
      canvas.drawCircle(Offset(eyeLeftX, eyeCenterY), eyeRadius * 0.85, fillPaint);
      canvas.drawCircle(Offset(eyeRightX, eyeCenterY), eyeRadius * 0.85, fillPaint);
      canvas.drawLine(Offset(size.width * 0.42, size.height * 0.7), Offset(size.width * 0.58, size.height * 0.7), paint);
    }
    else if (moodLevel == 4) {
      // Good: Curved happy eyes, small smile
      final pathL = Path()..moveTo(eyeLeftX - eyeRadius, eyeCenterY)..quadraticBezierTo(eyeLeftX, eyeCenterY - eyeRadius*1.5, eyeLeftX + eyeRadius, eyeCenterY);
      final pathR = Path()..moveTo(eyeRightX - eyeRadius, eyeCenterY)..quadraticBezierTo(eyeRightX, eyeCenterY - eyeRadius*1.5, eyeRightX + eyeRadius, eyeCenterY);
      canvas.drawPath(pathL, paint);
      canvas.drawPath(pathR, paint);
      
      final smile = Path()..moveTo(size.width * 0.35, size.height * 0.65)..quadraticBezierTo(size.width * 0.5, size.height * 0.85, size.width * 0.65, size.height * 0.65);
      canvas.drawPath(smile, paint);
    }
    else if (moodLevel == 5) {
      // Awesome: Curved happy eyes, open happy mouth, blush
      final pathL = Path()..moveTo(eyeLeftX - eyeRadius, eyeCenterY)..quadraticBezierTo(eyeLeftX, eyeCenterY - eyeRadius*1.5, eyeLeftX + eyeRadius, eyeCenterY);
      final pathR = Path()..moveTo(eyeRightX - eyeRadius, eyeCenterY)..quadraticBezierTo(eyeRightX, eyeCenterY - eyeRadius*1.5, eyeRightX + eyeRadius, eyeCenterY);
      canvas.drawPath(pathL, paint);
      canvas.drawPath(pathR, paint);
      
      // Blush
      canvas.drawCircle(Offset(eyeLeftX - size.width*0.12, size.height * 0.55), size.width * 0.15, blushPaint);
      canvas.drawCircle(Offset(eyeRightX + size.width*0.12, size.height * 0.55), size.width * 0.15, blushPaint);
      
      // Open mouth (D shape rotated)
      final mouth = Path()..moveTo(size.width * 0.3, size.height * 0.6)..quadraticBezierTo(size.width * 0.5, size.height * 1.0, size.width * 0.7, size.height * 0.6)..close();
      canvas.drawPath(mouth, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
