import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

// ИСПОЛЬЗУЕМ ПРАВИЛЬНЫЙ РАБОЧИЙ ПЛАГИН:
import 'package:ar_flutter_plugin_flutterflow/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_flutterflow/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_flutterflow/models/ar_node.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_location_manager.dart';

import 'blueprint_screen.dart';

class RoomMapperScreen extends StatefulWidget {
  const RoomMapperScreen({super.key});
  @override
  State<RoomMapperScreen> createState() => _RoomMapperScreenState();
}

class _RoomMapperScreenState extends State<RoomMapperScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  List<vector.Vector3> points =[];

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool canDraw = points.length >= 2;

    return Scaffold(
      appBar: AppBar(title: const Text("Разметка углов")),
      body: Stack(
        children:[
          ARView(onARViewCreated: onARViewCreated),
          Positioned(
            top: 20, left: 20, right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white.withOpacity(0.9),
              child: Text(
                points.length < 2 
                  ? "Поводи телефоном по полу!\nЗатем тапни в углы комнаты (осталось ${2 - points.length})" 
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
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => BlueprintScreen(points: points)));
          }
        },
      ),
    );
  }

  void onARViewCreated(
      ARSessionManager sessionManager,
      ARObjectManager objectManager,
      ARAnchorManager anchorManager,
      ARLocationManager locationManager) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    
    arSessionManager!.onInitialize(showPlanes: true, showFeaturePoints: false);
    arObjectManager!.onInitialize();

    arSessionManager!.onPlaneOrPointTap = (hits) async {
      if (hits.isNotEmpty) {
        // Берем координаты точки тапа
        final point = hits.first.worldTransform.getColumn(3).xyz;
        setState(() => points.add(point));

        // Ставим визуальный маркер (кубик) в угол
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