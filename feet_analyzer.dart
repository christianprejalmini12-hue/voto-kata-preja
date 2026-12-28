// --- 1. ESTRAZIONE PUNTI PIEDI (DESTRO E SINISTRO) ---
final leftAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];
final leftHeel = pose.landmarks[PoseLandmarkType.leftHeel];
final leftFootIndex = pose.landmarks[PoseLandmarkType.leftFootIndex];

final rightAnkle = pose.landmarks[PoseLandmarkType.rightAnkle];
final rightHeel = pose.landmarks[PoseLandmarkType.rightHeel];
final rightFootIndex = pose.landmarks[PoseLandmarkType.rightFootIndex];

if (leftAnkle != null && leftHeel != null && leftFootIndex != null &&
    rightAnkle != null && rightHeel != null && rightFootIndex != null) {
  
  // A. Controllo sollevamento tallone (Target FIJLKAM: tallone saldo a terra)
  // Se la Y del tallone sale molto rispetto alla punta (Y minore sullo schermo = più in alto)
  double leftHeelLift = (leftFootIndex.y - leftHeel.y);
  double rightHeelLift = (rightFootIndex.y - rightHeel.y);

  // Soglia massima consentita prima di rilevare tallone alzato (es. 25 pixel)
  bool isLeftHeelGrounded = leftHeelLift < 25.0;
  bool isRightHeelGrounded = rightHeelLift < 25.0;

  // B. Angolo di apertura/chiusura della caviglia (Caviglia -> Tallone -> Punta)
  double leftFootAngle = _calculateAngle(
    Point(leftAnkle.x, leftAnkle.y),
    Point(leftHeel.x, leftHeel.y),
    Point(leftFootIndex.x, leftFootIndex.y),
  );

  double rightFootAngle = _calculateAngle(
    Point(rightAnkle.x, rightAnkle.y),
    Point(rightHeel.x, rightHeel.y),
    Point(rightFootIndex.x, rightFootIndex.y),
  );

  // C. Penalità FIJLKAM per appoggio instabile o tallone sollevato
  double feetPenalty = 0.0;
  if (!isLeftHeelGrounded) feetPenalty += 0.25;
  if (!isRightHeelGrounded) feetPenalty += 0.25;

  bool areFeetValid = isLeftHeelGrounded && isRightHeelGrounded;
}
