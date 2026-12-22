"""Generate original short impact / cloth movement placeholder cues."""
import math, random, wave, struct
from pathlib import Path
r=random.Random(12)
root=Path(__file__).resolve().parents[1]/'audio'/'foley'
root.mkdir(parents=True,exist_ok=True)
for name,duration,freq in [('impact',.21,72),('swing',.22,160),('effort',.32,98)]:
    rate=22050; values=[]; n=0.
    for i in range(int(rate*duration)):
        t=i/rate; f=t/duration; n=n*.80+r.uniform(-1,1)*.20
        env=min(1.,f*32)*(1-f)**2
        sample=(math.sin(math.tau*(freq*t-15*f*f))*.32+n*.48)*env
        values.append(int(sample*25000))
    with wave.open(str(root/(name+'.wav')),'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(struct.pack('<'+'h'*len(values),*values))
