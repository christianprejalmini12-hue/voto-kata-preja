import cv2
import mediapipe as mp
import numpy as np

# Inizializzazione MediaPipe Pose
mp_pose = mp.solutions.pose
mp_drawing = mp.solutions.drawing_utils
pose = mp_pose.Pose(min_detection_confidence=0.5, min_tracking_confidence=0.5)

def calcola_angolo(a, b, c):
    """Calcola l'angolo in gradi tra tre punti (es. anca, ginocchio, caviglia)."""
    a = np.array(a)  # Anca
    b = np.array(b)  # Ginocchio
    c = np.array(c)  # Caviglia
    
    radianti = np.arctan2(c[1] - b[1], c[0] - b[0]) - np.arctan2(a[1] - b[1], a[0] - b[0])
    angolo = np.abs(radianti * 180.0 / np.pi)
    if angolo > 180.0:
        angolo = 360.0 - angolo
    return angolo

# Avvio cattura video dalla webcam (0)
cap = cv2.VideoCapture(0)

prev_hip_y = None
prev_wrist = None

while cap.isOpened():
    ret, frame = cap.read()
    if not ret:
        break
        
    image = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    results = pose.process(image)
    
    if results.pose_landmarks:
        landmarks = results.pose_landmarks.landmark
        mp_drawing.draw_landmarks(frame, results.pose_landmarks, mp_pose.POSE_CONNECTIONS)
        
        # --- A. PRESTAZIONE TECNICA (70%) ---
        # 1. Posizioni (Dachi): angolo ginocchio sinistro (Target Zenkutsu-dachi ~90°)
        anca = [landmarks[mp_pose.PoseLandmark.LEFT_HIP.value].x, landmarks[mp_pose.PoseLandmark.LEFT_HIP.value].y]
        ginocchio = [landmarks[mp_pose.PoseLandmark.LEFT_KNEE.value].x, landmarks[mp_pose.PoseLandmark.LEFT_KNEE.value].y]
        caviglia = [landmarks[mp_pose.PoseLandmark.LEFT_ANKLE.value].x, landmarks[mp_pose.PoseLandmark.LEFT_ANKLE.value].y]
        
        angolo = calcola_angolo(anca, ginocchio, caviglia)
        score_dachi = max(0.0, min(10.0, 10.0 - abs(90.0 - angolo) * 0.1))
        
        # 2. Controllo ed Equilibrio: oscillazione verticale del bacino
        oscillazione = abs(anca[1] - prev_hip_y) if prev_hip_y is not None else 0.0
        prev_hip_y = anca[1]
        score_equilibrio = max(0.0, min(10.0, 10.0 - (oscillazione * 150.0)))
        
        score_tecnico = (score_dachi * 0.6) + (score_equilibrio * 0.4)
        
        # --- B. PRESTAZIONE ATLETICA (30%) ---
        # Velocità ed Esplosività: spostamento rapido del polso (Tsuki / Uke)
        polso = np.array([landmarks[mp_pose.PoseLandmark.RIGHT_WRIST.value].x, landmarks[mp_pose.PoseLandmark.RIGHT_WRIST.value].y])
        velocita_polso = np.linalg.norm(polso - prev_wrist) if prev_wrist is not None else 0.0
        prev_wrist = polso
        score_atletico = max(5.0, min(10.0, 6.0 + (velocita_polso * 40.0)))
        
        # --- PUNTEGGIO FINALE WKF ---
        voto_finale = (score_tecnico * 0.7) + (score_atletico * 0.3)
        
        # Visualizzazione a schermo
        cv2.putText(frame, f"Angolo Ginocchio: {int(angolo)} deg", (10, 35), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 255, 0), 2)
        cv2.putText(frame, f"Tecnico (70%): {score_tecnico:.2f}", (10, 70), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 200, 0), 2)
        cv2.putText(frame, f"Atletico (30%): {score_atletico:.2f}", (10, 105), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 200, 0), 2)
        cv2.putText(frame, f"VOTO WKF: {voto_finale:.2f} / 10", (10, 145), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (0, 215, 255), 2)

    cv2.imshow('Arbitraggio Kata IA', frame)
    if cv2.waitKey(10) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()
