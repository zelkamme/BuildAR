import 'package:flutter/material.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Кабинет продавца'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Раздел для продавцов',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Здесь появятся метрики по продажам, товары и управление заказами.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: const [
                  ListTile(
                    leading: Icon(Icons.inventory_2_outlined),
                    title: Text('Мои товары'),
                    subtitle: Text('Управление ассортиментом и остатками'),
                    trailing: Icon(Icons.lock, size: 18),
                  ),
                  Divider(height: 0),
                  ListTile(
                    leading: Icon(Icons.bar_chart_outlined),
                    title: Text('Статистика'),
                    subtitle: Text('Доход, просмотры и конверсия'),
                    trailing: Icon(Icons.lock, size: 18),
                  ),
                  Divider(height: 0),
                  ListTile(
                    leading: Icon(Icons.local_shipping_outlined),
                    title: Text('Заказы'),
                    subtitle: Text('Управление отгрузками и статусами'),
                    trailing: Icon(Icons.lock, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'На этапе MVP раздел доступен в режиме предпросмотра. '
              'Полноценный функционал будет подключён после запуска покупательского сценария.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

