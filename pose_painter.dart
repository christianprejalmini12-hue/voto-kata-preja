// Estrazione coordinate ginocchio destro
final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee];

if (rightKnee != null) {
  double xDestro = rightKnee.x;
  double yDestro = rightKnee.y;
  double zDestro = rightKnee.z; // Profondità stimata
  double affidabilita = rightKnee.likelihood; // Da 0.0 a 1.0

  debugPrint("Ginocchio Destro -> X: $xDestro, Y: $yDestro, Z: $zDestro");
}final rightHip = pose.landmarks[PoseLandmarkType.rightHip];
final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee];
final rightAnkle = pose.landmarks[PoseLandmarkType.rightAnkle];

if (rightHip != null && rightKnee != null && rightAnkle != null) {
  double rightKneeAngle = _calculateAngle(
    Point(rightHip.x, rightHip.y),
    Point(rightKnee.x, rightKnee.y),
    Point(rightAnkle.x, rightAnkle.y),
  );
}
