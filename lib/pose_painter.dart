import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size absoluteImageSize;
  final InputImageRotation rotation;
  final bool isLegsValid;
  final bool isArmsValid;

  PosePainter(
    this.poses,
    this.absoluteImageSize,
    this.rotation, {
    this.isLegsValid = true,
    this.isArmsValid = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintJoint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 3.0
      ..color = Colors.amber;

    final paintTorso = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = Colors.cyanAccent;

    final paintLegs = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..color = isLegsValid ? Colors.greenAccent : Colors.redAccent;

    final paintArms = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..color = isArmsValid ? Colors.greenAccent : Colors.redAccent;

    for (final pose in poses) {
      void drawLine(PoseLandmarkType type1, PoseLandmarkType type2, Paint paint) {
        final joint1 = pose.landmarks[type1];
        final joint2 = pose.landmarks[type2];
        if (joint1 != null && joint2 != null) {
          canvas.drawLine(
            Offset(
              _translateX(joint1.x, size, absoluteImageSize, rotation),
              _translateY(joint1.y, size, absoluteImageSize, rotation),
            ),
            Offset(
              _translateX(joint2.x, size, absoluteImageSize, rotation),
              _translateY(joint2.y, size, absoluteImageSize, rotation),
            ),
            paint,
          );
        }
      }

      // Busto (Ciano)
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder, paintTorso);
      drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, paintTorso);
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, paintTorso);
      drawLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip, paintTorso);

      // Braccia (Verde se Hikite e tecnica corretti, Rosso se Hikite aperto)
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, paintArms);
      drawLine(PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist, paintArms);
      drawLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, paintArms);
      drawLine(PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist, paintArms);

      // Gambe (Verde se posizioni Dachi corrette, Rosso se errate)
      drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, paintLegs);
      drawLine(PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle, paintLegs);
      drawLine(PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, paintLegs);
      drawLine(PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle, paintLegs);

      // Articolazioni (Giallo Ambra)
      pose.landmarks.forEach((_, landmark) {
        canvas.drawCircle(
          Offset(
            _translateX(landmark.x, size, absoluteImageSize, rotation),
            _translateY(landmark.y, size, absoluteImageSize, rotation),
          ),
          5.5,
          paintJoint,
        );
      });
    }
  }

  double _translateX(double x, Size size, Size imageSize, InputImageRotation rotation) {
    switch (rotation) {
      case InputImageRotation.rotation90deg:
      case InputImageRotation.rotation270deg:
        return x * size.width / imageSize.height;
      default:
        return x * size.width / imageSize.width;
    }
  }

  double _translateY(double y, Size size, Size imageSize, InputImageRotation rotation) {
    switch (rotation) {
      case InputImageRotation.rotation90deg:
      case InputImageRotation.rotation270deg:
        return y * size.height / imageSize.width;
      default:
        return y * size.height / imageSize.height;
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.poses != poses ||
        oldDelegate.isLegsValid != isLegsValid ||
        oldDelegate.isArmsValid != isArmsValid;
  }
}
