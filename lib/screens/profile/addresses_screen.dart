import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/user_provider.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => context.read<UserProvider>().loadAddresses(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final addresses = userProvider.addresses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои адреса'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[50],
      body: addresses.isEmpty
          ? const Center(
              child: Text(
                'Добавьте первый адрес доставки',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final address = addresses[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      address['label'] ?? 'Адрес',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      [
                        address['city'],
                        address['street'],
                        if ((address['apartment'] ?? '').toString().isNotEmpty)
                          address['apartment'],
                      ].whereType<String>().join(', '),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => userProvider.removeAddress(
                        address['id'].toString(),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAddressSheet(context),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Добавить адрес'),
      ),
    );
  }

  void _showAddAddressSheet(BuildContext context) {
    final labelController = TextEditingController();
    final cityController = TextEditingController();
    final streetController = TextEditingController();
    final apartmentController = TextEditingController();
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Новый адрес',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTextField(labelController, 'Название (Дом, Офис...)'),
                _buildTextField(cityController, 'Город'),
                _buildTextField(streetController, 'Улица, дом'),
                _buildTextField(apartmentController, 'Квартира / офис (опционально)'),
                _buildTextField(commentController, 'Комментарий курьеру'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      if (cityController.text.trim().isEmpty ||
                          streetController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Заполните минимум город и улицу'),
                          ),
                        );
                        return;
                      }

                      final id =
                          DateTime.now().millisecondsSinceEpoch.toString();

                      context.read<UserProvider>().addAddress({
                            'id': id,
                            'label': labelController.text.trim().isEmpty
                                ? 'Адрес'
                                : labelController.text.trim(),
                            'city': cityController.text.trim(),
                            'street': streetController.text.trim(),
                            'apartment': apartmentController.text.trim(),
                            'comment': commentController.text.trim(),
                          });

                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'СОХРАНИТЬ',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
        ),
      ),
    );
  }
}

