import 'package:flutter/material.dart';

class KataReference {
  final String name;
  final String style;
  final String level; // Base, Intermedio, Avanzato, WKF Elite
  final double targetKneeAngle;
  final double targetHipHeightRatio;
  final List<Offset> idealSkeletonPoints; // Coordinate normalizzate (0.0 - 1.0)

  const KataReference({
    required this.name,
    required this.style,
    this.level = 'WKF',
    required this.targetKneeAngle,
    required this.targetHipHeightRatio,
    required this.idealSkeletonPoints,
  });
}

// Scheletro di base riutilizzabile quando aggiungi un Kata veloce
const List<Offset> _defaultSkeleton = [
  Offset(0.50, 0.18), // 0 Testa
  Offset(0.50, 0.28), // 1 Collo
  Offset(0.42, 0.30), // 2 Spalla SX
  Offset(0.58, 0.30), // 3 Spalla DX
  Offset(0.32, 0.38), // 4 Gomito SX
  Offset(0.24, 0.45), // 5 Polso SX
  Offset(0.65, 0.36), // 6 Gomito DX
  Offset(0.60, 0.44), // 7 Polso DX
  Offset(0.45, 0.52), // 8 Anca SX
  Offset(0.55, 0.52), // 9 Anca DX
  Offset(0.32, 0.68), // 10 Ginocchio SX
  Offset(0.28, 0.88), // 11 Caviglia SX
  Offset(0.68, 0.68), // 12 Ginocchio DX
  Offset(0.76, 0.88), // 13 Caviglia DX
];

KataReference _k(
  String name,
  String style,
  String level,
  double knee,
  double hip,
) =>
    KataReference(
      name: name,
      style: style,
      level: level,
      targetKneeAngle: knee,
      targetHipHeightRatio: hip,
      idealSkeletonPoints: _defaultSkeleton,
    );

// Lista aggiornata: rimossi Goju-Ryu e Wado-Ryu; mantenuti Shotokan e Shito-Ryu
final List<KataReference> listaKataDisponibili = [
  // --- RICHIESTI IN EVIDENZA ---
  _k('Unsu', 'Shotokan', 'WKF Elite', 88.0, 0.66),
  _k('Gojushiho Sho', 'Shotokan', 'WKF Elite', 89.0, 0.65),
  _k('Gojushiho Dai', 'Shotokan', 'WKF Elite', 89.0, 0.65),

  // --- SHOTOKAN (BASE / INTERMEDIO / AVANZATO) ---
  _k('Heian Shodan', 'Shotokan', 'Base', 92.0, 0.62),
  _k('Heian Nidan', 'Shotokan', 'Base', 95.0, 0.60),
  _k('Heian Sandan', 'Shotokan', 'Base', 94.0, 0.61),
  _k('Heian Yondan', 'Shotokan', 'Intermedio', 91.0, 0.63),
  _k('Heian Godan', 'Shotokan', 'Intermedio', 90.0, 0.64),
  _k('Tekki Shodan', 'Shotokan', 'Intermedio', 88.0, 0.68),
  _k('Tekki Nidan', 'Shotokan', 'Avanzato', 87.0, 0.69),
  _k('Tekki Sandan', 'Shotokan', 'Avanzato', 87.0, 0.69),
  _k('Bassai Dai', 'Shotokan', 'Avanzato', 88.0, 0.65),
  _k('Bassai Sho', 'Shotokan', 'Avanzato', 89.0, 0.64),
  _k('Kanku Dai', 'Shotokan', 'Avanzato', 90.0, 0.61),
  _k('Kanku Sho', 'Shotokan', 'Avanzato', 90.0, 0.62),
  _k('Enpi', 'Shotokan', 'Avanzato', 90.0, 0.64),
  _k('Jion', 'Shotokan', 'Avanzato', 91.0, 0.63),
  _k('Jiin', 'Shotokan', 'Avanzato', 91.0, 0.63),
  _k('Jitte', 'Shotokan', 'Avanzato', 90.0, 0.64),
  _k('Hangetsu', 'Shotokan', 'Avanzato', 92.0, 0.66),
  _k('Gankaku', 'Shotokan', 'Avanzato', 90.0, 0.64),
  _k('Empi (Variante)', 'Shotokan', 'WKF Elite', 90.0, 0.64),
  _k('Chinte', 'Shotokan', 'WKF Elite', 91.0, 0.63),
  _k('Meikyo', 'Shotokan', 'Avanzato', 90.0, 0.63),
  _k('Wankan', 'Shotokan', 'Avanzato', 91.0, 0.62),
  _k('Sochin', 'Shotokan', 'Avanzato', 86.0, 0.68),
  _k('Nijushiho', 'Shotokan', 'WKF Elite', 89.0, 0.65),
  _k('Jiin / Rohai', 'Shotokan', 'WKF Elite', 90.0, 0.63),

  // --- SHITO-RYU (INCLUSI FAMIGLIE WKF) ---
  _k('Pinan Shodan', 'Shito-Ryu', 'Base', 93.0, 0.61),
  _k('Pinan Nidan', 'Shito-Ryu', 'Base', 92.0, 0.62),
  _k('Pinan Sandan', 'Shito-Ryu', 'Base', 93.0, 0.61),
  _k('Pinan Yondan', 'Shito-Ryu', 'Intermedio', 91.0, 0.63),
  _k('Pinan Godan', 'Shito-Ryu', 'Intermedio', 90.0, 0.64),
  _k('Naifanchi Shodan', 'Shito-Ryu', 'Intermedio', 88.0, 0.67),
  _k('Naifanchi Nidan', 'Shito-Ryu', 'Avanzato', 88.0, 0.67),
  _k('Naifanchi Sandan', 'Shito-Ryu', 'Avanzato', 88.0, 0.67),
  _k('Passai', 'Shito-Ryu', 'Avanzato', 89.0, 0.65),
  _k('Matsumura Bassai', 'Shito-Ryu', 'WKF Elite', 89.0, 0.65),
  _k('Kosokun Dai', 'Shito-Ryu', 'Avanzato', 90.0, 0.62),
  _k('Kosokun Sho', 'Shito-Ryu', 'Avanzato', 90.0, 0.62),
  _k('Chatanyara Kushanku', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
  _k('Seisan', 'Shito-Ryu', 'Avanzato', 90.0, 0.64),
  _k('Seienchin', 'Shito-Ryu', 'WKF Elite', 89.0, 0.65),
  _k('Matsukaze', 'Shito-Ryu', 'Avanzato', 91.0, 0.63),
  _k('Nipaipo', 'Shito-Ryu', 'WKF Elite', 89.0, 0.65),
  _k('Papuren', 'Shito-Ryu', 'WKF Elite', 90.0, 0.64),
  _k('Annanko', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
  _k('Anan', 'Shito-Ryu', 'WKF Elite', 89.0, 0.64),
  _k('Anan Dai', 'Shito-Ryu', 'WKF Elite', 89.0, 0.64),
  _k('Ohan', 'Shito-Ryu', 'WKF Elite', 89.0, 0.64),
  _k('Ohan Dai', 'Shito-Ryu', 'WKF Elite', 89.0, 0.64),
  _k('Tomari Bassai', 'Shito-Ryu', 'WKF Elite', 89.0, 0.65),
  _k('Aoyagi', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
  _k('Juroku', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
  _k('Shinpa', 'Shito-Ryu', 'WKF Elite', 90.0, 0.64),
  _k('Shinsei', 'Shito-Ryu', 'WKF Elite', 90.0, 0.64),
  _k('Chibana no Kushanku', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
  _k('Shihou Kosokun', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
  _k('Useishi (Gojushiho)', 'Shito-Ryu', 'WKF Elite', 89.0, 0.65),
  _k('Hawashi', 'Shito-Ryu', 'WKF Elite', 90.0, 0.63),
];

// Helper per aggiungere un Kata al volo da codice o da un futuro form nell'app
void aggiungiNuovoKata({
  required String name,
  String style = 'Shotokan',
  String level = 'Personalizzato',
  double targetKneeAngle = 90.0,
  double targetHipHeightRatio = 0.63,
  List<Offset>? idealSkeletonPoints,
}) {
  listaKataDisponibili.add(
    KataReference(
      name: name,
      style: style,
      level: level,
      targetKneeAngle: targetKneeAngle,
      targetHipHeightRatio: targetHipHeightRatio,
      idealSkeletonPoints: idealSkeletonPoints ?? _defaultSkeleton,
    ),
  );
}
