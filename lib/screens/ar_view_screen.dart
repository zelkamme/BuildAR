import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../models/product.dart';

class ARViewScreen extends StatefulWidget {
  final List<Product> products;
  const ARViewScreen({super.key, required this.products});

  @override
  State<ARViewScreen> createState() => _ARViewScreenState();
}

class _ARViewScreenState extends State<ARViewScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  late Product selectedProduct;
  
  // СОХРАНЯЕМ ТЕКУЩИЙ ОБЪЕКТ СЮДА
  ARNode? currentNode;

  @override
  void initState() {
    super.initState();
    selectedProduct = widget.products.first;
  }

  // Обязательно очищаем сессию при выходе
  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Примерка мебели")),
      body: Stack(
        children: [
          ARView(onARViewCreated: onARViewCreated),
          Positioned(
            bottom: 30, left: 0, right: 0, height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.products.length,
              itemBuilder: (context, i) {
                final p = widget.products[i];
                return GestureDetector(
                  onTap: () {
                    setState(() => selectedProduct = p);
                    // Если выбрали новый товар - удаляем старый с экрана
                    if (currentNode != null) {
                      arObjectManager?.removeNode(currentNode!);
                      currentNode = null;
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selectedProduct == p ? Colors.blue : Colors.black54,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(child: Text(p.name, style: const TextStyle(color: Colors.white))),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void onARViewCreated(
      ARSessionManager session,
      ARObjectManager object,
      arAnchorManager,
      arLocationManager) {
    arSessionManager = session;
    arObjectManager = object;

    // ВЫРУБАЕМ ЖЕСТЫ! ИМЕННО ИЗ-ЗА НИХ ВЫЛЕЗАЕТ РУКА-ОБУЧАЛКА
    arSessionManager!.onInitialize(
      showPlanes: true,
      showFeaturePoints: false, 
      handlePans: false,     // СМЕРТЬ РУКЕ
      handleRotation: false, // СМЕРТЬ РУКЕ
    );
    arObjectManager!.onInitialize();

    arSessionManager!.onPlaneOrPointTap = (hits) async {
      if (hits.isNotEmpty) {
        final hit = hits.first;
        final point = hit.worldTransform.getColumn(3).xyz;

        // 1. ЕСЛИ УТКА УЖЕ СТОИТ НА ЭКРАНЕ -> УБИРАЕМ ЕЁ
        if (currentNode != null) {
          arObjectManager!.removeNode(currentNode!);
        }

        // 2. СОЗДАЕМ НОВУЮ УТКУ В ТОМ МЕСТЕ, КУДА ТЫ ТАПНУЛ
        final node = ARNode(
          type: NodeType.webGLB,
          uri: selectedProduct.modelUrl,
          scale: vector.Vector3(selectedProduct.scale, selectedProduct.scale, selectedProduct.scale),
          position: point, // Позиция тапа
        );
        
        // 3. СТАВИМ НА ПОЛ И ЗАПОМИНАЕМ
        bool? didAdd = await arObjectManager!.addNode(node);
        if (didAdd != null && didAdd) {
          currentNode = node;
        }
      }
    };
  }
}