import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'kata_models.dart';
import 'self_evaluation_screen.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('Errore inizializzazione fotocamera: $e');
  }
  runApp(const VotoKataPrejaApp());
}

class VotoKataPrejaApp extends StatelessWidget {
  const VotoKataPrejaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Voto Kata Preja',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        primaryColor: Colors.amber,
      ),
      home: const KataSelectionHome(),
    );
  }
}

class KataSelectionHome extends StatefulWidget {
  const KataSelectionHome({super.key});

  @override
  State<KataSelectionHome> createState() => _KataSelectionHomeState();
}

class _KataSelectionHomeState extends State<KataSelectionHome> {
  CameraController? _cameraController;
  bool _isProcessing = false;
  List<Pose> _detectedPoses = [];
  KataReference _selectedKata = listaKataDisponibili.first;

  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.base,
    ),
  );

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) return;

    final camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await _cameraController!.initialize();

    _cameraController!.startImageStream((CameraImage image) {
      if (_isProcessing) return;
      _isProcessing = true;
      _processFrame(image);
    });

    if (mounted) setState(() {});
  }

  Future<void> _processFrame(CameraImage image) async {
    if (_cameraController == null) {
      _isProcessing = false;
      return;
    }

    final camera = _cameraController!.description;
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) {
      _isProcessing = false;
      return;
    }

    final plane = image.planes.first;
    final inputImage = InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
            InputImageRotation.rotation0deg,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );

    try {
      final poses = await _poseDetector.processImage(inputImage);
      if (mounted) {
        setState(() {
          _detectedPoses = poses;
        });
      }
    } catch (e) {
      debugPrint('Errore rilevamento posa: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  void _startSession() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fotocamera non pronta o non disponibile su questo dispositivo.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SelfEvaluationFlow(
          cameraController: _cameraController!,
          detectedPoses: _detectedPoses,
          selectedKata: _selectedKata,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('🥋 Voto Kata Preja — Arbitro IA'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '1. Seleziona il Kata da eseguire',
              style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Lista dei Kata presi da kata_models.dart
            Expanded(
              child: ListView.builder(
                itemCount: listaKataDisponibili.length,
                itemBuilder: (context, index) {
                  final kata = listaKataDisponibili[index];
                  final isSelected = kata.name == _selectedKata.name;

                  return Card(
                    color: isSelected ? Colors.amber.withOpacity(0.18) : const Color(0xFF161B22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? Colors.amber : Colors.white12,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.sports_martial_arts,
                        color: isSelected ? Colors.amber : Colors.white54,
                        size: 30,
                      ),
                      title: Text(
                        kata.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Text(
                        'Stile: ${kata.style} • Target ginocchio: ${kata.targetKneeAngle.toInt()}°',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.amber)
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedKata = kata;
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Pulsante per avviare il flusso: Autovalutazione -> 3 Vignette 3D -> Confronto
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _startSession,
              icon: const Icon(Icons.arrow_forward_rounded, size: 26),
              label: Text(
                'PROSEGUI CON ${ _selectedKata.name.toUpperCase() }',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
