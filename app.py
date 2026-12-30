import streamlit as st
import cv2
import mediapipe as mp
import numpy as np
import tempfile
import pandas as pd

st.set_page_config(page_title="Voto Kata Preja - IA Referee", page_icon="🥋", layout="wide")
st.title("🥋 Voto Kata Preja — Arbitro IA & Punteggio WKF")

mp_solutions = getattr(mp, "solutions", None)
if mp_solutions is not None:
    mp_pose = mp_solutions.pose
    mp_drawing = mp_solutions.drawing_utils
else:
    mp_pose = None
    mp_drawing = None

def calcola_angolo(a, b, c):
    a, b, c = np.array(a), np.array(b), np.array(c)
    radianti = np.arctan2(c[1] - b[1], c[0] - b[0]) - np.arctan2(a[1] - b[1], a[0] - b[0])
    angolo = np.abs(radianti * 180.0 / np.pi)
    return 360.0 - angolo if angolo > 180.0 else angolo
KATA_LIST = [
    "Heian Shodan",
    "Heian Nidan",
    "Heian Sandan",
    "Heian Yondan",
    "Heian Godan",
    "Tekki Shodan",
    "Bassai Dai",
    "Kanku Dai",
    "Kanku Sho",
    "Unsu",
    "Enpi",
    "Jion",
    "Anan",
]
def analizza_video(video_path):
    cap = cv2.VideoCapture(video_path)
    fps = int(cap.get(cv2.CAP_PROP_FPS)) or 30
    w = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    h = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
    total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))

    out_file = tempfile.NamedTemporaryFile(delete=False, suffix=".mp4")
    out = cv2.VideoWriter(out_file.name, cv2.VideoWriter_fourcc(*"mp4v"), fps, (w, h))

    pose = mp_pose.Pose(min_detection_confidence=0.5, min_tracking_confidence=0.5)
    angoli_ginocchio = []
    oscillazioni_bacino = []
    prev_hip_y = None

    progress = st.progress(0)
    frame_idx = 0

    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break
        frame_idx += 1

        rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        res = pose.process(rgb)

        if res.pose_landmarks:
            lm = res.pose_landmarks.landmark
            hip = [lm[mp_pose.PoseLandmark.LEFT_HIP.value].x, lm[mp_pose.PoseLandmark.LEFT_HIP.value].y]
            knee = [lm[mp_pose.PoseLandmark.LEFT_KNEE.value].x, lm[mp_pose.PoseLandmark.LEFT_KNEE.value].y]
            ankle = [lm[mp_pose.PoseLandmark.LEFT_ANKLE.value].x, lm[mp_pose.PoseLandmark.LEFT_ANKLE.value].y]

            ang = calcola_angolo(hip, knee, ankle)
            angoli_ginocchio.append(ang)

            if prev_hip_y is not None:
                oscillazioni_bacino.append(abs(hip[1] - prev_hip_y))
            prev_hip_y = hip[1]

            colore = (0, 255, 127) if 85 <= ang <= 100 else (0, 0, 255)
            mp_drawing.draw_landmarks(
                frame, res.pose_landmarks, mp_pose.POSE_CONNECTIONS,
                mp_drawing.DrawingSpec(color=(0, 215, 255), thickness=2, circle_radius=3),
                mp_drawing.DrawingSpec(color=colore, thickness=2)
            )
            cv2.putText(frame, f"Ginocchio: {int(ang)} deg", (30, 50), cv2.FONT_HERSHEY_SIMPLEX, 1, colore, 2)

        out.write(frame)
        if total_frames > 0:
            progress.progress(min(frame_idx / total_frames, 1.0))

    cap.release()
    out.release()
    pose.close()
    progress.empty()

    if angoli_ginocchio:
        deviazione = np.mean([abs(92 - a) for a in angoli_ginocchio])
        score_tech = max(0.0, min(10.0, 10.0 - (deviazione * 0.12)))
        stab_media = np.mean(oscillazioni_bacino) if oscillazioni_bacino else 0.0
        score_ath = max(0.0, min(10.0, 10.0 - (stab_media * 110)))
        score_tot = (score_tech * 0.7) + (score_ath * 0.3)
    else:
        score_tech = score_ath = score_tot = 0.0

    return out_file.name, score_tech, score_ath, score_tot, angoli_ginocchio

st.sidebar.header("⚙️ Controlli")
kata_scelto = st.sidebar.selectbox("Seleziona Kata", ["Heian Shodan", "Heian Nidan", "Bassai Dai", "Kanku Dai", "Anan"])
uploaded_file = st.sidebar.file_uploader("Carica video del Kata (MP4, MOV, AVI)", type=["mp4", "mov", "avi"])

if uploaded_file:
    tfile = tempfile.NamedTemporaryFile(delete=False)
    tfile.write(uploaded_file.read())

    col1, col2 = st.columns(2)
    with col1:
        st.subheader("Video Originale")
        st.video(uploaded_file)

    if st.sidebar.button("🚀 Avvia Arbitraggio IA"):
        with st.spinner(f"Analisi {kata_scelto} in corso..."):
            vid_out, s_tech, s_ath, s_tot, angoli = analizza_video(tfile.name)

        with col2:
            st.subheader("Video Analizzato (Pose Tracking)")
            st.video(vid_out)

        st.markdown("---")
        st.subheader(f"📊 Referto Arbitrale WKF — {kata_scelto}")
        c1, c2, c3 = st.columns(3)
        c1.metric("Voto Totale WKF", f"{s_tot:.2f} / 10.0")
        c2.metric("Prestazione Tecnica (70%)", f"{s_tech:.2f} / 10.0")
        c3.metric("Prestazione Atletica (30%)", f"{s_ath:.2f} / 10.0")

        if angoli:
            st.line_chart(pd.DataFrame({"Frame": range(len(angoli)), "Angolo Ginocchio (°)": angoli}).set_index("Frame"))
else:
    st.info("👈 Carica un video nella barra a sinistra per iniziare l'analisi.")
  
