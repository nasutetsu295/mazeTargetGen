import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:math';
import 'dart:html' as html; // Web用
import 'package:flutter/foundation.dart' show kIsWeb;

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: VictimGenPage(),
  ));
}

class VictimGenPage extends StatefulWidget {
  const VictimGenPage({super.key});

  @override
  State<VictimGenPage> createState() => _VictimGenPageState();
}

class _VictimGenPageState extends State<VictimGenPage> {
  final GlobalKey _globalKey = GlobalKey();

  // ルールに基づく数値定義
  final Map<String, int> colorValues = {
    'Black': -2, 'Red': -1, 'Yellow': 0, 'Green': 1, 'Blue': 2,
  };

  final Map<String, Color> colorMap = {
    'Black': Colors.black, 'Red': Colors.red, 'Yellow': Colors.yellow,
    'Green': Colors.green, 'Blue': Colors.blue,
  };

  List<String> currentRings = ['Black', 'Yellow', 'Yellow', 'Green', 'Blue'];
  int targetSumValue = 2;

  void _generateRandom() {
    setState(() {
      currentRings = List.generate(
        5, (_) => colorMap.keys.elementAt(Random().nextInt(colorMap.length)),
      );
    });
  }

  void _generateTargetedRandom() {
    setState(() {
      for (int i = 0; i < 1000; i++) {
        List<String> trial = List.generate(
          5, (_) => colorMap.keys.elementAt(Random().nextInt(colorMap.length)),
        );
        int s = trial.fold(0, (sum, name) => sum + colorValues[name]!);
        if (s == targetSumValue) {
          currentRings = trial;
          break;
        }
      }
    });
  }

  int get totalSum => currentRings.fold(0, (sum, name) => sum + colorValues[name]!);

  Future<void> _exportToPng() async {
    try {
      RenderRepaintBoundary? boundary =
          _globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      Uint8List pngBytes = byteData.buffer.asUint8List();

      final String colorNames = currentRings.join('-').toLowerCase();
      final String fileName = "${colorNames}_sum$totalSum.png";

      if (kIsWeb) {
        final blob = html.Blob([pngBytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)..setAttribute("download", fileName)..click();
        html.Url.revokeObjectUrl(url);
      }
    } catch (e) {
      print("Export error: $e");
    }
  }

  // ルールに基づくステータス表示
  String returnVictimStatus(int totalsum) {
    if (totalsum == 0) return "Confirmed (No Kits)";
    if (totalsum == 1) return "Confirmed (One Kit)";
    if (totalsum == 2) return "Confirmed (Two Kits)";
    return "Fake Target (Misidentification: -5pts)";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Victim maker"), backgroundColor: Colors.blueGrey),
      body: Row(
        children: [
          // 左側：ターゲット表示とステータス
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  RepaintBoundary(
                    key: _globalKey,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(30),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _buildRing(250, colorMap[currentRings[0]]!, true),
                          _buildRing(200, colorMap[currentRings[1]]!, true),
                          _buildRing(150, colorMap[currentRings[2]]!, true),
                          _buildRing(100, colorMap[currentRings[3]]!, true),
                          _buildRing(50, colorMap[currentRings[4]]!, false), // 中心は線なし
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text("Total：$totalSum", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold,fontFamily: 'Courier',)),
                  Text(
                    returnVictimStatus(totalSum),
                    style: TextStyle(
                      fontSize: 22, 
                      fontWeight: FontWeight.bold, 
                      color: (totalSum >= 0 && totalSum <= 2) ? Colors.blueGrey : Colors.redAccent,fontFamily: 'Courier'
                    )
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // 右側：操作パネル
          Container(
            width: 320,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(left: BorderSide(color: Colors.grey[300]!)), // 修正箇所
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Color specifications", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16,fontFamily: 'Courier')),
                  const SizedBox(height: 10),
                  ...List.generate(5, (index) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("layer ${5 - index}: "),
                      DropdownButton<String>(
                        value: currentRings[index],
                        items: colorMap.keys.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (val) => setState(() => currentRings[index] = val!),
                      ),
                    ],
                  )),
                  const Divider(height: 40),
                  const Text("Target value", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16,fontFamily: 'Courier')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Target value: "),
                      DropdownButton<int>(
                        value: targetSumValue,
                        items: [-2, -1, 0, 1, 2, 3].map((i) => DropdownMenuItem(value: i, child: Text(i.toString()))).toList(),
                        onChanged: (val) => setState(() => targetSumValue = val!),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(onPressed: _generateTargetedRandom, child: const Text("generate")),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _generateRandom,
                      icon: const Icon(Icons.shuffle),
                      label: const Text("random generate"),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _exportToPng,
                      icon: const Icon(Icons.download),
                      label: const Text("Export as PNG"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.green[100],
                        foregroundColor: Colors.green[900],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // showBorder引数を追加して、画面上での見やすさを調整
  Widget _buildRing(double size, Color color, bool showBorder) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color, 
        shape: BoxShape.circle,
        // 白い線を消すのが基本だが、同色隣接時に見えないため、
        // 画面上でのみ非常に薄い境界線を付ける（PNGにはほぼ影響しない）
        border: showBorder ? Border.all(color: Colors.white10, width: 0.5) : null,
      ),
    );
  }
}