"""Audios originais do Setor 05 no jogo. 509: tres canais (X, Y, Z); o Godot so toca mono e estereo, entao X e Y vao num arquivo e Z noutro.  512: copia do arquivo do site."""
import wave,subprocess,shutil,numpy as np,os
S="C:/Users/lucas/Documents/Projetos programação/Sites/RegressaoAMedia/public/arquivos/s5/"; D="C:/dm-work/f02/jogo/assets/fita02/som/"; TMP="C:/dm-work/f02/"
w=wave.open(S+"RAM-509_comunicador.wav"); sr=w.getframerate(); a=np.frombuffer(w.readframes(w.getnframes()),dtype="<i2").reshape(-1,3)
for nome,cs in (("ram509_xy",(0,1)),("ram509_z",(2,))):
    t=TMP+nome+".wav"; o=wave.open(t,"wb"); o.setnchannels(len(cs)); o.setsampwidth(2); o.setframerate(sr); o.writeframes(np.ascontiguousarray(a[:,cs]).astype("<i2").tobytes()); o.close()
    subprocess.run(["ffmpeg","-y","-v","error","-i",t,"-c:a","libvorbis","-q:a","6",D+nome+".ogg"],check=True); os.remove(t)
shutil.copy(S+"RAM-512_caixa_gravada.ogg",D+"ram512_caixa.ogg")
