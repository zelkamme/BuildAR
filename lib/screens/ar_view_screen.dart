import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

import 'package:ar_flutter_plugin_flutterflow/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_flutterflow/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_flutterflow/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_flutterflow/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_flutterflow/models/ar_node.dart';
import 'package:ar_flutter_plugin_flutterflow/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_flutterflow/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_flutterflow/managers/ar_location_manager.dart';

class ARViewScreen extends StatefulWidget {
  final List<dynamic>? products;
  final String? singleModelUrl;

  const ARViewScreen({
    Key? key,
    this.products,
    this.singleModelUrl,
  }) : super(key: key);

  @override
  _ARViewScreenState createState() => _ARViewScreenState();
}

class _ARViewScreenState extends State<ARViewScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  ARAnchorManager? arAnchorManager;

  List<ARNode> nodes = [];
  List<ARAnchor> anchors =[];

  // Дефолтная модель (Стул), если в товаре нет ссылки на 3D
  String activeModelUrl = "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/SheenChair/glTF-Binary/SheenChair.glb";

  @override
  void initState() {
    super.initState();
    if (widget.singleModelUrl != null) {
      activeModelUrl = widget.singleModelUrl!;
    } else if (widget.products != null && widget.products!.isNotEmpty) {
      try {
        // Пробуем взять ссылку из товара, если поля нет - оставляем стул
        activeModelUrl = widget.products![0].model3dUrl ?? activeModelUrl;
      } catch (e) {
        // Игнорируем ошибку, если в классе Product нет поля model3dUrl
      }
    }
  }

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Примерка мебели'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions:[
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: onRemoveEverything,
            tooltip: "Очистить комнату",
          )
        ],
      ),
      body: Stack(
        children:[
          ARView(
            onARViewCreated: onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontal,
          ),
          const Positioned(
            top: 20, left: 20, right: 20,
            child: Card(
              color: Colors.white70,
              child: Padding(
                padding: EdgeInsets.all(12.0),
                child: Text(
                  "1. Наведи камеру на пол.\n2. Тапни по сетке, чтобы поставить мебель.\n3. Двигай одним пальцем, крути двумя.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          if (widget.products != null && widget.products!.isNotEmpty)
            Align(
              alignment: FractionalOffset.bottomCenter,
              child: Container(
                color: Colors.white.withOpacity(0.9),
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.products!.length,
                  itemBuilder: (context, index) {
                    final product = widget.products![index];
                    
                    String productUrl = "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/SheenChair/glTF-Binary/SheenChair.glb";
                    try { productUrl = product.model3dUrl ?? productUrl; } catch (e) {}

                    String productName = "Товар";
                    try { productName = product.name; } catch (e) {}

                    final isSelected = activeModelUrl == productUrl;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          activeModelUrl = productUrl;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.black : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? Colors.blueAccent : Colors.transparent,
                            width: 2,
                          )
                        ),
                        child: Center(
                          child: Text(
                            productName,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
        ],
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
    arAnchorManager = anchorManager;

    arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showAnimatedGuide: false,
      handlePans: true,
      handleRotation: true,
    );
    arObjectManager!.onInitialize();
    arSessionManager!.onPlaneOrPointTap = onPlaneOrPointTapped;
  }

  Future<void> onPlaneOrPointTapped(List<ARHitTestResult> hitTestResults) async {
    ARHitTestResult? singleHitTestResult;
    for (var result in hitTestResults) {
      if (result.type == ARHitTestResultType.plane) {
        singleHitTestResult = result;
        break;
      }
    }

    if (singleHitTestResult != null) {
      var newAnchor = ARPlaneAnchor(transformation: singleHitTestResult.worldTransform);
      bool? didAddAnchor = await arAnchorManager!.addAnchor(newAnchor);

      if (didAddAnchor == true) {
        anchors.add(newAnchor);

        var newNode = ARNode(
          type: NodeType.webGLB,
          uri: activeModelUrl,
          scale: vector.Vector3(0.5, 0.5, 0.5), 
          position: vector.Vector3(0.0, 0.0, 0.0),
          rotation: vector.Vector4(1.0, 0.0, 0.0, 0.0),
        );

        bool? didAddNodeToAnchor = await arObjectManager!.addNode(newNode, planeAnchor: newAnchor);
        if (didAddNodeToAnchor == true) {
          nodes.add(newNode);
        } else {
          arAnchorManager!.removeAnchor(newAnchor);
        }
      }
    }
  }

  Future<void> onRemoveEverything() async {
    for (var anchor in anchors) {
      arAnchorManager!.removeAnchor(anchor);
    }
    anchors.clear();
    nodes.clear();
  }
}