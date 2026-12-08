#!/usr/bin/env python3
"""Generate four additional original GrowCrafter dub-house instrumentals.
100 BPM, restrained deep-house pulse, warm sub, dub chords, analogue pads.
No third-party samples, loops, soundfonts or external recordings.
"""
from pathlib import Path
import math, wave
import numpy as np

SR=44100
BPM=100.0
BEAT=60.0/BPM
BAR=4*BEAT
BARS=32
N=int(round(BAR*BARS*SR))
OUT=Path("assets/audio/music/variants")
OUT.mkdir(parents=True, exist_ok=True)

# Each arrangement has its own harmonic identity and rhythmic phrasing while
# staying inside the approved GrowCrafter sonic brief.
TRACKS = [
 ("night_shift", 20261209, [
  [38,50,57,60,64,69], [34,46,53,57,60,64],
  [41,53,60,64,67,72], [36,48,55,62,64,67]], [1.5,3.5], .24, .055),
 ("glass_garden", 20261210, [
  [45,57,60,64,67,71], [40,52,59,62,64,69],
  [43,55,59,62,66,69], [38,50,57,62,64,69]], [1.0,2.75], .21, .048),
 ("soft_circuit", 20261211, [
  [36,48,55,59,62,65], [41,53,57,60,64,69],
  [34,46,53,58,60,65], [39,51,58,62,65,69]], [1.75,3.0], .22, .052),
 ("blue_hour", 20261212, [
  [40,52,55,59,62,66], [35,47,54,57,61,64],
  [37,49,56,59,64,68], [42,54,57,61,64,69]], [1.25,3.25], .20, .050),
]

def hz(m): return 440.0*2.0**((m-69)/12.0)
def pan(x,p=0.0):
 a=(p+1)*math.pi/4
 return np.stack((x*math.cos(a),x*math.sin(a)),axis=1)
def add(dst,start,x,gain=1.0,p=0.0):
 if start>=N:return
 if x.ndim==1:x=pan(x,p)
 end=min(N,start+len(x))
 if end>start:dst[start:end]+=x[:end-start]*gain

def render(name,seed,chords,stab_beats,kick_gain,hat_gain):
 rng=np.random.default_rng(seed)
 mix=np.zeros((N,2),dtype=np.float64)
 # Rounded, soft four-on-the-floor kick; no aggressive transient.
 L=int(.34*SR); t=np.arange(L)/SR
 kick=np.sin(2*np.pi*(47*t+34*.055*(1-np.exp(-t/.055))))*np.exp(-t/.112)
 kick+=.075*np.sin(2*np.pi*165*t)*np.exp(-t/.010)
 for b in range(BARS*4):
  add(mix,int(b*BEAT*SR),kick,kick_gain*(.96 if b%4 else 1.0))
 # Muted clap only on 2 and 4, with occasional omissions.
 for b in range(BARS*4):
  if b%4 not in (1,3) or ((b//4)%4==3 and b%4==3): continue
  L=int(.19*SR); t=np.arange(L)/SR; n=rng.normal(0,1,L); lp=np.zeros(L)
  for i in range(1,L): lp[i]=lp[i-1]+.20*(n[i]-lp[i-1])
  clap=lp*np.exp(-t/.055)*.42+np.sin(2*np.pi*178*t)*np.exp(-t/.03)*.08
  add(mix,int(b*BEAT*SR),clap,.12)
 # Dark, quiet offbeat hats.
 L=int(.065*SR); t=np.arange(L)/SR
 for e in range(BARS*8):
  if e%2==0 or (e//8)%8==7 and e%8==7: continue
  n=rng.normal(0,1,L); high=np.concatenate(([0.],np.diff(n)))
  add(mix,int(e*(BEAT/2)*SR),high*np.exp(-t/.015),hat_gain,p=(-.18 if e%4 else .18))
 # Warm sub bass: long root notes and sparse fifth pickups.
 for bar in range(BARS):
  root=chords[(bar//8)%4][0]
  for off,note,dur,g in [(0.,root,.82,.19),(2.5,root+7,.34,.085)]:
   L=int(dur*BAR*SR); t=np.arange(L)/SR; f=hz(note)
   env=(1-np.exp(-t/.02))*np.exp(-t/(dur*BAR*.72))
   bass=(.38*np.sin(2*np.pi*(f/2)*t)+.72*np.sin(2*np.pi*f*t)+.12*np.sin(4*np.pi*f*t+.2))*env
   add(mix,int((bar+off/4)*BAR*SR),bass,g)
 # Slow analogue-style pad, with gentle detune and restrained stereo drift.
 for cb in range(0,BARS,8):
  notes=chords[(cb//8)%4]; L=8*int(BAR*SR); t=np.arange(L)/SR
  env=np.minimum(1,t/3.2)*np.minimum(1,(L/SR-t)/2.4)
  lfo=.86+.14*np.sin(2*np.pi*.047*t+cb*.2)
  pad=np.zeros(L)
  for j,note in enumerate(notes[1:]):
   f=hz(note)*(1+(j-2)*.0015)
   pad+=(.62*np.sin(2*np.pi*f*t)+.14*np.sin(4*np.pi*f*t+.3))/(1+j*.28)
  pad=pad/5*env*lfo
  add(mix,cb*int(BAR*SR),np.stack((pad*.82,np.roll(pad,int(.014*SR))*.82),axis=1),.105)
 # Sparse dub stabs and soft ping-pong delay.
 stabs=np.zeros((N,2))
 for bar in range(BARS):
  chord=chords[(bar//8)%4]
  for beat in stab_beats:
   start=int((bar+beat/4)*BAR*SR); L=int(.78*SR); t=np.arange(L)/SR
   env=(1-np.exp(-t/.012))*np.exp(-t/.27); tone=np.zeros(L)
   for j,note in enumerate(chord[1:]):
    f=hz(note); tone+=(np.sin(2*np.pi*f*t+j*.13)+.16*np.sin(4*np.pi*f*t))/(1+j*.38)
   add(stabs,start,tone/4.8*env,.22,p=(-.13 if beat<2 else .13))
 for delay,fb,swap in [(.48,.38,True),(.96,.22,False),(1.44,.12,True)]:
  echo=np.roll(stabs,int(delay*SR),axis=0)
  if swap: echo=echo[:,::-1]
  stabs+=echo*fb
 mix+=stabs*.72
 # Smooth saturation and headroom. 12 ms fades prevent edge clicks.
 mix=np.tanh(mix*1.25)/1.25
 peak=np.max(np.abs(mix))
 if peak>0: mix*=min(.86/peak,1.0)
 fade_n=int(.012*SR); fade=np.linspace(0,1,fade_n,endpoint=False)
 mix[:fade_n]*=fade[:,None]; mix[-fade_n:]*=fade[::-1,None]
 full=np.tile(mix,(3,1))
 full=np.clip(full,-.999,.999)
 path=Path(f"growcrafter_{name}.wav")
 with wave.open(str(path),"wb") as wf:
  wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(SR)
  wf.writeframes((full*32767).astype("<i2").tobytes())
 print(f"{path}: {len(full)/SR:.3f}s, {SR}Hz stereo, peak={np.max(np.abs(full)):.4f}")

for track in TRACKS:
 render(*track)
