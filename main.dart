// --- 1. ESTRAZIONE PUNTI TESTA ---
final nose = pose.landmarks[PoseLandmarkType.nose];
final leftEar = pose.landmarks[PoseLandmarkType.leftEar];
final rightEar = pose.landmarks[PoseLandmarkType.rightEar];

if (nose != null && leftEar != null && rightEar != null) {
  // Inclinazione laterale della testa (Roll - Target <= 12°)
  double earDeltaY = (leftEar.y - rightEar.y).abs();
  double earDeltaX = (leftEar.x - rightEar.x).abs();
  double headTilt = (atan2(earDeltaY, earDeltaX) * 180.0 / pi);

  // Direzione dello sguardo (Chakugan - rotazione orizzontale)
  double earMidX = (leftEar.x + rightEar.x) / 2.0;
  double gazeOffset = nose.x - earMidX;

  String gazeDirection = "CENTRO (FRONTALE)";
  if (gazeOffset > 18.0) {
    gazeDirection = "SGUARDO A SINISTRA";
  } else if (gazeOffset < -18.0) {
    gazeDirection = "SGUARDO A DESTRA";
  }

  // Calcolo penalità se la testa si inclina oltre 12 gradi
  double headPenalty = headTilt > 12.0 ? (headTilt - 12.0) * 0.08 : 0.0;
  bool isHeadValid = headTilt <= 12.0;
}
