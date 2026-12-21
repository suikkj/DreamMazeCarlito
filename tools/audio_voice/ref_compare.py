"""Compara referência (YouTube, só análise) x som atual: LUFS, centroide, 85% roll-off, crest, banda 2-8k, LRA."""
import subprocess, sys, re
from pathlib import Path
import numpy as np
from scipy.io import wavfile
ROOT=Path(__file__).resolve().parents[2]; FF="C:/yt-dlp/ffmpeg.exe"
def load(p):
    r=subprocess.run([FF,"-loglevel","error","-i",str(p),"-ac","1","-ar","44100","-f","f32le","-"],capture_output=True)
    return np.frombuffer(r.stdout,dtype=np.float32)
def lufs(p):
    r=subprocess.run([FF,"-i",str(p),"-af","ebur128=peak=true","-f","null","-"],capture_output=True,text=True).stderr
    i=re.findall(r"I:\s+(-?[\d.]+) LUFS",r); lra=re.findall(r"LRA:\s+([\d.]+) LU",r)
    return float(i[-1]) if i else float("nan"), float(lra[-1]) if lra else float("nan")
def feat(p):
    x=load(p)[:44100*60]; 
    n=len(x)//2048*2048; X=np.abs(np.fft.rfft(x[:n].reshape(-1,2048)*np.hanning(2048),axis=1)).mean(0); f=np.fft.rfftfreq(2048,1/44100)
    cen=(X*f).sum()/X.sum(); c=np.cumsum(X)/X.sum(); ro=f[np.searchsorted(c,.85)]
    hi=X[(f>2000)&(f<8000)].sum()/X.sum(); lo=X[f<200].sum()/X.sum()
    rms=np.sqrt((x**2).mean()); crest=20*np.log10(np.abs(x).max()/(rms+1e-9))
    L,lra=lufs(p); return L,lra,cen,ro,lo*100,hi*100,crest
pairs=[("music_caretaker_s3","music_menu"),("music_safe_evilwithin","music_safe"),("music_chase_tension","music_chase"),
("music_analog_playlist","music_office"),("amb_found_footage","amb_maze"),("amb_analog_horror","room_tone"),("amb_elevator","elevator_motor"),
("sfx_door_creak","door_creak"),("sfx_footsteps_hall","step_concrete_1"),("sfx_footsteps_metal","step_metal_1"),("sfx_vhs_insert","vhs_insert"),
("sfx_vcr_mech","vhs_eject"),("sfx_breath_monster","creature_breath"),("sfx_jumpscare_viol","stinger"),("sfx_stinger_hit","stinger_low"),("sfx_musicbox","baby_music")]
print(f"{'par':44s} {'LUFS':>6} {'LRA':>5} {'cent':>6} {'r85':>6} {'<200%':>6} {'2-8k%':>6} {'crest':>6}")
for ref,cur in pairs:
    for tag,p in (("REF",ROOT/"audio_refs"/f"{ref}.wav"),("jogo",ROOT/"assets/audio"/f"{cur}.ogg")):
        L,lra,c,r,lo,hi,cr=feat(p); print(f"{tag} {ref if tag=='REF' else cur:40s} {L:6.1f} {lra:5.1f} {c:6.0f} {r:6.0f} {lo:6.1f} {hi:6.1f} {cr:6.1f}")
