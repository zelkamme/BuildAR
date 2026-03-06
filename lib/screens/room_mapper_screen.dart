import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import 'blueprint_screen.dart';

class RoomMapperScreen extends StatefulWidget {
  const RoomMapperScreen({super.key});
  @override
  State<RoomMapperScreen> createState() => _RoomMapperScreenState();
}

class _RoomMapperScreenState extends State<RoomMapperScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  List<vector.Vector3> points = [];

  @override
  Widget build(BuildContext context) {
    bool canDraw = points.length >= 2;

    return Scaffold(
      appBar: AppBar(title: const Text("Разметка углов")),
      body: Stack(
        children: [
          ARView(onARViewCreated: onARViewCreated),
          Positioned(
            top: 20, left: 20, right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: Text(
                points.length < 2 
                  ? "Сначала поводи телефоном по полу!\nЗатем поставь еще ${2 - points.length} точки" 
                  : "Точек: ${points.length}. Жми построить план!",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: canDraw ? Colors.green : Colors.grey,
        icon: const Icon(Icons.architecture, color: Colors.white),
        label: const Text("Построить план", style: TextStyle(color: Colors.white)),
        onPressed: () {
          if (canDraw) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => BlueprintScreen(points: points)));
          }
        },
      ),
    );
  }

  void onARViewCreated(session, object, anchor, location) {
    arSessionManager = session;
    arObjectManager = object;
    arSessionManager!.onInitialize(showPlanes: true, showFeaturePoints: false);
    arObjectManager!.onInitialize();

    arSessionManager!.onPlaneOrPointTap = (hits) async {
      if (hits.isNotEmpty) {
        final point = hits.first.worldTransform.getColumn(3).xyz;
        setState(() => points.add(point));

        // ИСПОЛЬЗУЕМ ВЕБ-МАРКЕР (НИКАКИХ ЛОКАЛЬНЫХ ФАЙЛОВ!)
        final node = ARNode(
          type: NodeType.webGLB,
          uri: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Box/glTF-Binary/Box.glb",
          scale: vector.Vector3(0.05, 0.05, 0.05),
          position: point,
        );
        await arObjectManager!.addNode(node);
      }
    };
  }
}