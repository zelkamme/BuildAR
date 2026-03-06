import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import 'dart:math';
import '../data/cart_controller.dart';
import 'ar_view_screen.dart';

class BlueprintScreen extends StatelessWidget {
  final List<vector.Vector3> points;
  const BlueprintScreen({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Технический план", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: RoomPainter(points),
          );
        },
      ),
      
      // КНОПКА ПЕРЕХОДА В РАССТАНОВКУ
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        icon: const Icon(Icons.chair, color: Colors.white),
        label: const Text("Расставить мебель из корзины", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          // Берем товары из корзины и передаем в AR режим
          final items = CartController().items.value;
          // Используем pushReplacement чтобы закрыть чертеж и открыть AR Мебель
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ARViewScreen(products: items)));
        },
      ),
    );
  }
}

class RoomPainter extends CustomPainter {
  final List<vector.Vector3> points;
  RoomPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    double minX = points.map((p) => p.x).reduce(min);
    double maxX = points.map((p) => p.x).reduce(max);
    double minZ = points.map((p) => p.z).reduce(min);
    double maxZ = points.map((p) => p.z).reduce(max);

    double roomW = maxX - minX;
    double roomH = maxZ - minZ;
    if (roomW == 0) roomW = 0.1;
    if (roomH == 0) roomH = 0.1;

    double scale = min(size.width / roomW, size.height / roomH) * 0.7;
    double dx = size.width / 2 - (minX + roomW / 2) * scale;
    double dy = size.height / 2 - (minZ + roomH / 2) * scale;

    final wallPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      Offset p1 = Offset(points[i].x * scale + dx, points[i].z * scale + dy);
      canvas.drawCircle(p1, 3, Paint()..color = Colors.black);

      int nextIndex = (i + 1) % points.length;
      if (i < points.length - 1 || points.length > 2) {
        if (i == points.length - 1 && points.length <= 2) continue;
        
        Offset p2 = Offset(points[nextIndex].x * scale + dx, points[nextIndex].z * scale + dy);
        canvas.drawLine(p1, p2, wallPaint);

        double dist = points[i].distanceTo(points[nextIndex]);
        _drawText(canvas, "${dist.toStringAsFixed(2)}m", (p1 + p2) / 2);
      }
    }
  }

  void _drawText(Canvas canvas, String text, Offset pos) {
    final tp = TextPainter(
      text: TextSpan(
        text: text, 
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12, backgroundColor: Colors.white)
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}