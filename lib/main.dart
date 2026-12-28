import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'pose_painter.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: KataRefereeApp(),
  ));
}

class KataRefereeApp extends StatefulWidget {
  const KataRefereeApp({super.key});

  @override
  State<KataRefereeApp> createState() => _KataRefereeAppState();
}

class _KataRefereeAppState extends State<KataRefereeApp> {
  CameraController? _cameraController;
  bool _isProcessing = false;

  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.base,
    ),
  );

  // Metriche ufficiali FIJLKAM / WKF
  double _frontKneeAngle = 95.0;
  double _backKneeAngle = 175.0;
  double _technicalScore = 8.0; // Peso 70%
  double _athleticScore = 8.0;  // Peso 30%
  double _fijlkamTotalScore = 8.0; // Scala 5.0 - 10.0
  double? _prevHipY;

  List<Pose> _detectedPoses = [];
  Size? _imageSize;
  InputImageRotation _imageRotation = InputImageRotation.rotation0deg;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _initCamera() async {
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
    final InputImage? inputImage = _inputImageFromCameraImage(image);
    if (inputImage == null) {
      _isProcessing = false;
      return;
    }

    try {
      final List<Pose> poses = await _poseDetector.processImage(inputImage);

      if (mounted) {
        setState(() {
          _detectedPoses = poses;
          _imageSize = Size(image.width.toDouble(), image.height.toDouble());
          _imageRotation = inputImage.metadata?.rotation ?? InputImageRotation.rotation0deg;
        });
      }

      if (poses.isNotEmpty) {
        final pose = poses.first;

        final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
        final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee];
        final leftAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];

        final rightHip = pose.landmarks[PoseLandmarkType.rightHip];
        final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee];
        final rightAnkle = pose.landmarks[PoseLandmarkType.rightAnkle];

        if (leftHip != null && leftKnee != null && leftAnkle != null &&
            rightHip != null && rightKnee != null && rightAnkle != null) {
          
          // 1. Angoli ginocchia destra e sinistra
          double leftAngle = _calculateAngle(
            Point(leftHip.x, leftHip.y),
            Point(leftKnee.x, leftKnee.y),
            Point(leftAnkle.x, leftAnkle.y),
          );

          double rightAngle = _calculateAngle(
            Point(rightHip.x, rightHip.y),
            Point(rightKnee.x, rightKnee.y),
            Point(rightAnkle.x, rightAnkle.y),
          );

          double frontKnee = min(leftAngle, rightAngle);
          double backKnee = max(leftAngle, rightAngle);

          // 2. Calcolo Prestazione Tecnica (70% - Precisione Dachi)
          double frontError = (95.0 - frontKnee).abs();
          double backError = backKnee < 168.0 ? (168.0 - backKnee) : 0.0;
          double rawTech = 10.0 - (frontError * 0.05) - (backError * 0.07);
          double techScore = rawTech.clamp(5.0, 10.0);

          // 3. Calcolo Prestazione Atletica (30% - Stabilità Baricentro e Kime)
          double currentHipY = (leftHip.y + rightHip.y) / 2.0;
          double stabilityPenalty = 0.0;
          if (_prevHipY != null) {
            double deltaY = (currentHipY - _prevHipY!).abs();
            if (deltaY > 12.0) {
              stabilityPenalty = (deltaY - 12.0) * 0.06;
            }
          }
          _prevHipY = currentHipY;
          double athScore = (10.0 - stabilityPenalty).clamp(5.0, 10.0);

          // 4. Voto Totale FIJLKAM / WKF (70% Tecnica + 30% Atletica)
          double totalScore = ((techScore * 0.70) + (athScore * 0.30)).clamp(5.0, 10.0);

          setState(() {
            _frontKneeAngle = frontKnee;
            _backKneeAngle = backKnee;
            _technicalScore = techScore;
            _athleticScore = athScore;
            _fijlkamTotalScore = totalScore;
          });
        }
      }
    } catch (e) {
      debugPrint("Errore analisi frame: $e");
    } finally {
      _isProcessing = false;
    }
  }

  double _calculateAngle(Point<double> a, Point<double> b, Point<double> c) {
    double radians = atan2(c.y - b.y, c.x - b.x) - atan2(a.y - b.y, a.x - b.x);
    double angle = (radians * 180.0 / pi).abs();
    if (angle > 180.0) angle = 360.0 - angle;
    return angle;
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_cameraController == null) return null;
    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;

    final InputImageFormat? format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final plane = image.planes.first;

    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotationValue.fromRawValue(sensorOrientation) ?? InputImageRotationValue.rotation0deg,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    bool isFrontKneeGood = _frontKneeAngle >= 88 && _frontKneeAngle <= 102;
    bool isBackKneeGood = _backKneeAngle >= 168;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          if (_detectedPoses.isNotEmpty && _imageSize != null)
            CustomPaint(
              painter: PosePainter(
                _detectedPoses,
                _imageSize!,
                _imageRotation,
                isFormValid: isFrontKneeGood && isBackKneeGood,
              ),
            ),
          Positioned(
            top: 45,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blueAccent, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "VOTO KATA PREJA (FIJLKAM)",
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _fijlkamTotalScore.toStringAsFixed(2),
                        style: const TextStyle(color: Colors.amber, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Tecnica (70%): ${_technicalScore.toStringAsFixed(1)}",
                        style: const TextStyle(color: Colors.cyanAccent, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Atletica (30%): ${_athleticScore.toStringAsFixed(1)}",
                        style: const TextStyle(color: Colors.orangeAccent, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Ginocchio Avanti (90°-100°):", style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(
                        "${_frontKneeAngle.toInt()}°",
                        style: TextStyle(
                          color: isFrontKneeGood ? Colors.greenAccent : Colors.redAccent,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Ginocchio Dietro (>168°):", style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(
                        "${_backKneeAngle.toInt()}°",
                        style: TextStyle(
                          color: isBackKneeGood ? Colors.greenAccent : Colors.redAccent,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
