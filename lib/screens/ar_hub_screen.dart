import 'package:flutter/material.dart';
import 'room_mapper_screen.dart';
import '../data/cart_controller.dart';

class ARHubScreen extends StatelessWidget {
  const ARHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("AR Пространство", style: TextStyle(color: Colors.black)), backgroundColor: Colors.white, elevation: 0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                child: Icon(Icons.view_in_ar, size: 80, color: Colors.blue[600]),
              ),
              const SizedBox(height: 30),
              const Text("Примерка в вашей комнате", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              const Text(
                "Шаг 1. Замерьте комнату с помощью AR\nШаг 2. Расставьте товары, добавленные в корзину", 
                textAlign: TextAlign.center, 
                style: TextStyle(color: Colors.grey, fontSize: 16, height: 1.5)
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: const Icon(Icons.architecture, color: Colors.white),
                  label: const Text("НАЧАТЬ ЗАМЕР И РАССТАНОВКУ", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    // Проверяем, есть ли что-то в корзине
                    if (CartController().items.value.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Сначала добавьте товары в корзину!")));
                    } else {
                      // Запускаем процесс разметки
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomMapperScreen()));
                    }
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}