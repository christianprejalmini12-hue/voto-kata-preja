import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'kata_models.dart';

class KataComparisonScreen extends StatefulWidget {
  final CameraController cameraController;
  final List<Pose> detectedPoses;
  final KataReference selectedKata;

  const KataComparisonScreen({
    super.key,
    required this.cameraController,
    required this.detectedPoses,
    required this.selectedKata,
  });

  @override
  State<KataComparisonScreen> createState() => _KataComparisonScreenState();
}

class _KataComparisonScreenState extends State<KataComparisonScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _aiPulseController;

  @override
  void initState() {
    super.initState();
    // Animazione fluida per simulare il respiro/movimento del modello IA ideale
    _aiPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _aiPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: Text(
          'Analisi 3D: ${widget.selectedKata.name}',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            // --- RIGA SUPERIORE: VIGNETTA 1 (REALE) + VIGNETTA 2 (IA IDEALE) ---
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  // VIGNETTA 1: Persona Reale nel video
                  Expanded(
                    child: _buildPanelCard(
                      title: '1. ATLETA REALE',
                      borderColor: Colors.amber,
                      child: widget.cameraController.value.isInitialized
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CameraPreview(widget.cameraController),
                            )
                          : const Center(
                              child: Icon(Icons.videocam_off, color: Colors.white54, size: 40),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // VIGNETTA 2: IA Ideale (Esecuzione Perfetta)
                  Expanded(
                    child: _buildPanelCard(
                      title: '2. IA IDEALE (WKF)',
                      borderColor: Colors.cyanAccent,
                      child: AnimatedBuilder(
                        animation: _aiPulseController,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: IdealAISkeletonPainter(
                              points: widget.selectedKata.idealSkeletonPoints,
                              animationValue: _aiPulseController.value,
                              is3DOverlay: false,
                            ),
                            child: Container(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // --- RIGA INFERIORE: VIGNETTA 3 (REALE + IA SOVRAPPOSTA IN 3D) ---
            Expanded(
              flex: 5,
              child: _buildPanelCard(
                title: '3. CONFRONTO 3D SOVRAPPOSTO (REALE vs IA)',
                borderColor: Colors.greenAccent,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Sfondo: Video della persona reale
                    if (widget.cameraController.value.isInitialized)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CameraPreview(widget.cameraController),
                      ),

                    // Layer 1: Griglia prospettica 3D del Tatami
                    CustomPaint(
                      painter: Tatami3DGridPainter(),
                    ),

                    // Layer 2: Scheletro della persona reale (Verde/Rosso)
                    CustomPaint(
                      painter: RealUserSkeletonPainter(
                        poses: widget.detectedPoses,
                      ),
                    ),

                    // Layer 3: Modello IA ideale sovrapposto in 3D (Ciano olografico)
                    AnimatedBuilder(
                      animation: _aiPulseController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: IdealAISkeletonPainter(
                            points: widget.selectedKata.idealSkeletonPoints,
                            animationValue: _aiPulseController.value,
                            is3DOverlay: true,
                          ),
                        );
                      },
                    ),

                    // Legenda in basso a destra nella vignetta 3
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, color: Colors.amber, size: 10),
                            SizedBox(width: 4),
                            Text('Tu', style: TextStyle(color: Colors.white, fontSize: 11)),
                            SizedBox(width: 10),
                            Icon(Icons.circle, color: Colors.cyanAccent, size: 10),
                            SizedBox(width: 4),
                            Text('IA 3D Perfetta', style: TextStyle(color: Colors.cyanAccent, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanelCard({
    required String title,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor.withOpacity(0.8), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
              color: borderColor.withOpacity(0.15),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Text(
              title,
              style: TextStyle(
                color: borderColor,
                fontWeight: FontWeight.bold,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// --- PAINTER 1: DISEGNA L'IA IDEALE (SINGOLA O SOVRAPPOSTA IN 3D) ---
class IdealAISkeletonPainter extends CustomPainter {
  final List<Offset> points;
  final double animationValue;
  final bool is3DOverlay;

  IdealAISkeletonPainter({
    required this.points,
    required this.animationValue,
    required this.is3DOverlay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 14) return;

    // Effetto profondità 3D (ombra e alone olografico)
    final shadowPaint = Paint()
      ..color = Colors.blueAccent.withOpacity(is3DOverlay ? 0.35 : 0.5)
      ..strokeWidth = is3DOverlay ? 8.0 : 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final bonePaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(is3DOverlay ? 0.85 : 1.0)
      ..strokeWidth = is3DOverlay ? 3.5 : 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Leggera oscillazione verticale per simulare la postura viva dell'IA
    final double dyOffset = (animationValue - 0.5) * 6.0;

    Offset toCanvas(Offset norm) {
      // Se in modalità 3D sovrapposta, applica una leggera prospettiva
      double perspectiveShift = is3DOverlay ? (norm.y - 0.5) * 12.0 : 0.0;
      return Offset(
        norm.dx * size.width + perspectiveShift,
        norm.dy * size.height + dyOffset,
      );
    }

    final List<List<int>> connections = [
      [0, 1], // Testa - Collo
      [2, 3], // Spalle
      [2, 4], [4, 5], // Braccio SX
      [3, 6], [6, 7], // Braccio DX
      [2, 8], [3, 9], [8, 9], // Busto
      [8, 10], [10, 11], // Gamba SX
      [9, 12], [12, 13], // Gamba DX
    ];

    for (var pair in connections) {
      final p1 = toCanvas(points[pair[0]]);
      final p2 = toCanvas(points[pair[1]]);
      canvas.drawLine(p1.translate(3, 3), p2.translate(3, 3), shadowPaint); // Ombra 3D
      canvas.drawLine(p1, p2, bonePaint);
    }

    // Disegna testa 3D
    final headCenter = toCanvas(points[0]);
    canvas.drawCircle(headCenter, is3DOverlay ? 14 : 11, shadowPaint);
    canvas.drawCircle(headCenter, is3DOverlay ? 12 : 9, bonePaint);

    // Disegna articolazioni
    for (int i = 1; i < points.length; i++) {
      canvas.drawCircle(toCanvas(points[i]), is3DOverlay ? 4.5 : 3.5, jointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant IdealAISkeletonPainter oldDelegate) => true;
}

// --- PAINTER 2: DISEGNA LO SCHELETRO REALE DELL'UTENTE ---
class RealUserSkeletonPainter extends CustomPainter {
  final List<Pose> poses;

  RealUserSkeletonPainter({required this.poses});

  @override
  void paint(Canvas canvas, Size size) {
    if (poses.isEmpty) return;

    final userPaint = Paint()
      ..color = Colors.amber
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = Colors.redAccent
      ..style = PaintingStyle.fill;

    final pose = poses.first;
    // Scala normalizzata su tela
    void drawBone(PoseLandmarkType a, PoseLandmarkType b) {
      final l1 = pose.landmarks[a];
      final l2 = pose.landmarks[b];
      if (l1 != null && l2 != null) {
        final p1 = Offset((l1.x / 480) * size.width, (l1.y / 640) * size.height);
        final p2 = Offset((l2.x / 480) * size.width, (l2.y / 640) * size.height);
        canvas.drawLine(p1, p2, userPaint);
        canvas.drawCircle(p1, 4.0, jointPaint);
        canvas.drawCircle(p2, 4.0, jointPaint);
      }
    }

    drawBone(PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder);
    drawBone(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow);
    drawBone(PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);
    drawBone(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow);
    drawBone(PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist);
    drawBone(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip);
    drawBone(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip);
    drawBone(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip);
    drawBone(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee);
    drawBone(PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle);
    drawBone(PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee);
    drawBone(PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle);
  }

  @override
  bool shouldRepaint(covariant RealUserSkeletonPainter oldDelegate) => true;
}

// --- PAINTER 3: GRIGLIA PROSPETTICA 3D DEL TATAMI ---
class Tatami3DGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.18)
      ..strokeWidth = 1.0;

    final horizonY = size.height * 0.72;
    final bottomY = size.height;

    // Linee orizzontali di profondità
    for (int i = 0; i <= 4; i++) {
      double t = i / 4.0;
      double y = horizonY + (bottomY - horizonY) * (t * t);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Linee verticali convergenti in prospettiva 3D
    for (int i = -4; i <= 4; i++) {
      double topX = size.width * 0.5 + (i * size.width * 0.08);
      double bottomX = size.width * 0.5 + (i * size.width * 0.22);
      canvas.drawLine(Offset(topX, horizonY), Offset(bottomX, bottomY), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
