"""Original non-language vocal cues. Deterministic formant synthesis; no samples,
no actor imitation or external model. NumPy and FFmpeg required to regenerate."""
import numpy as np
from pathlib import Path
import subprocess, wave, tempfile
RATE=24000
ROOT=Path(__file__).resolve().parents[1]/"audio/voice/cues"
# base pitch, tract scaling, roughness, breath; distinct broad voice categories
PROFILES={"minh":(92,0.91,0.17,0.065),"male_young":(132,1.0,0.045,0.035),
          "male_older":(104,0.95,0.26,0.13),"female_young":(215,1.18,0.035,0.06),
          "female_older":(174,1.12,0.16,0.14),"child":(295,1.35,0.025,0.05)}
VOWELS={"m":(245,1100,2350),"uh":(430,1200,2500),"a":(690,1370,2550),"o":(420,830,2450),"e":(520,1850,2700)}
PHRASES=[["m","uh","m"],["uh","a","o"],["m","e","uh"]]

def cue(profile,variant):
    f0,tract,rough,breath=PROFILES[profile]
    rng=np.random.default_rng(2032+list(PROFILES).index(profile)*103+variant)
    chunks=[]
    for i,vowel in enumerate(PHRASES[variant]):
        dur=float(rng.uniform(.16,.25)) if i!=2 else .24
        t=np.arange(int(dur*RATE))/RATE
        n=len(t); rel=t/dur
        pitch=f0*(1+(.07 if variant==1 else -.05)*rel+.025*np.sin(2*np.pi*5*t)+rough*.07*np.sin(2*np.pi*31*t))
        if i==2:pitch*=1-.15*rel
        phase=np.cumsum(pitch)*2*np.pi/RATE
        freqs=np.array(VOWELS[vowel])*tract
        sig=np.zeros(n)
        for k in range(1, min(58,int(6500/f0))):
            hz=k*f0
            resonance=sum(a*np.exp(-.5*((hz-f)/bw)**2) for f,bw,a in zip(freqs,[85,150,240],[1,.63,.32]))
            gain=(.12+resonance)/(k**.85)
            sig+=gain*np.sin(k*phase+(.06*k if k%2 else 0))
        # soft breath and slight amplitude rasp; envelope creates natural syllables
        noise=rng.normal(0,1,n)
        noise=np.concatenate(([0],np.diff(noise)))
        sig=(sig+breath*noise*.35)*(1+rough*.25*np.sin(2*np.pi*38*t))
        env=np.minimum(1,rel/.14)*np.minimum(1,(1-rel)/.23)
        sig*=np.maximum(0,env)*(.95 if i!=2 else .72)
        chunks.append(sig);chunks.append(np.zeros(int(RATE*(.032 if i!=2 else .09))))
    y=np.concatenate(chunks)
    y=np.tanh(y*.9); y=y/(max(.001,np.max(np.abs(y))))*.59
    return (y*32767).astype("<i2")

for profile in PROFILES:
    folder=ROOT/profile;folder.mkdir(parents=True,exist_ok=True)
    for idx in range(3):
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/"cue.wav"
            with wave.open(str(path),"wb") as w:
                w.setnchannels(1);w.setsampwidth(2);w.setframerate(RATE);w.writeframes(cue(profile,idx).tobytes())
            subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(path),"-c:a","libvorbis","-q:a","4",str(folder/f"cue_{idx+1}.ogg")],check=True)
print(f"{len(PROFILES)*3} original nonverbal cues generated")
