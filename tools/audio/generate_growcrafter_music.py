#!/usr/bin/env python3
"""Original CC0-free-by-origin procedural dub-house loop; no external samples."""
from pathlib import Path
import math, wave
import numpy as np

SR=44100
BPM=100.0
BEAT=60.0/BPM
BAR=4*BEAT
BARS=32
N=int(round(BAR*BARS*SR))
rng=np.random.default_rng(20261208)
chords=[
 [38,50,57,60,64,69],  # Dm9
 [34,46,53,57,60,64],  # Bbmaj7
 [41,53,60,64,67,72],  # Fmaj9
 [36,48,55,62,64,67],  # Cadd9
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
mix=np.zeros((N,2),dtype=np.float64)

# Soft round kick, four-on-the-floor, restrained transient.
L=int(.34*SR); t=np.arange(L)/SR
kick=np.sin(2*np.pi*(47*t+38*.055*(1-np.exp(-t/.055))))*np.exp(-t/.105)
kick+=.10*np.sin(2*np.pi*180*t)*np.exp(-t/.009)
for b in range(BARS*4):
 v=.82 if b%4==0 else .72
 add(mix,int(b*BEAT*SR),kick,v)

# Muted clap/snare on 2 and 4.
for b in range(BARS*4):
 if b%4 not in (1,3):continue
 if (b//4)%4==3 and b%4==3:continue
 L=int(.19*SR); t=np.arange(L)/SR; n=rng.normal(0,1,L); lp=np.zeros(L)
 for i in range(1,L):lp[i]=lp[i-1]+.22*(n[i]-lp[i-1])
 clap=lp*np.exp(-t/.052)*.50+np.sin(2*np.pi*185*t)*np.exp(-t/.028)*.10
 add(mix,int(b*BEAT*SR),clap,.15)

# Dark closed hats on offbeat eighths.
L=int(.065*SR); t=np.arange(L)/SR
for e in range(BARS*8):
 if e%2==0:continue
 if e//8%8==7 and e%8==7:continue
 n=rng.normal(0,1,L); high=np.concatenate(([0.],np.diff(n)))
 hat=high*np.exp(-t/.014)
 add(mix,int(e*(BEAT/2)*SR),hat,.052,p=(-.18 if e%4 else .18))

# Sub bass with restrained upper harmonic and a fifth pickup.
for bar in range(BARS):
 root=chords[(bar//8)%4][0]
 for off,note,dur,g in [(0.,root,.78,.20),(2.5,root+7,.38,.105)]:
  L=int(dur*BAR*SR); t=np.arange(L)/SR; f=hz(note)
  env=(1-np.exp(-t/.018))*np.exp(-t/(dur*BAR*.68))
  bass=(.35*np.sin(2*np.pi*(f/2)*t)+.75*np.sin(2*np.pi*f*t)+.18*np.sin(4*np.pi*f*t+.2))*env
  add(mix,int((bar+off/4)*BAR*SR),bass,g)

# Warm wide analogue pad, four slowly changing ninth/major-seventh chords.
for cb in range(0,BARS,8):
 notes=chords[(cb//8)%4]; L=8*int(BAR*SR); t=np.arange(L)/SR
 env=np.minimum(1,t/2.8)*np.minimum(1,(L/SR-t)/2.0)
 lfo=.82+.18*np.sin(2*np.pi*.055*t+cb)
 pad=np.zeros(L)
 for j,note in enumerate(notes[1:]):
  f=hz(note)*(1+(j-2)*.0017)
  pad+=(.62*np.sin(2*np.pi*f*t)+.18*np.sin(4*np.pi*f*t+.3))/(1+j*.24)
 pad=pad/5*env*lfo
 stereo=np.stack((pad*.82,np.roll(pad,int(.012*SR))*.82),axis=1)
 add(mix,cb*int(BAR*SR),stereo,.105)

# Dub chord stabs and circular ping-pong echo.
stabs=np.zeros((N,2))
for bar in range(BARS):
 chord=chords[(bar//8)%4]
 for beat,vel in [(1.5,1.0),(3.5,.76)]:
  start=int((bar+beat/4)*BAR*SR); L=int(.72*SR); t=np.arange(L)/SR
  env=(1-np.exp(-t/.008))*np.exp(-t/.24); tone=np.zeros(L)
  for j,note in enumerate(chord[1:]):
   f=hz(note); tone+=(np.sin(2*np.pi*f*t+j*.13)+.22*np.sin(4*np.pi*f*t))/(1+j*.35)
  add(stabs,start,tone/4.5*env,.24*vel,p=(-.15 if beat<2 else .15))
for delay,fb,swap in [(.45,.42,True),(.90,.25,False),(1.35,.14,True)]:
 d=int(delay*SR); echo=np.roll(stabs,d,axis=0)
 if swap:echo=echo[:,::-1]
 stabs+=echo*fb
mix+=stabs*.72

# Very quiet filtered room-noise bed; deterministic and sample-generated.
noise=rng.normal(0,1,N); room=np.zeros(N)
for i in range(1,N):room[i]=room[i-1]*.985+noise[i]*.015
room=room/max(1e-9,np.max(np.abs(room)))*.006
mix[:,0]+=room; mix[:,1]+=np.roll(room,int(.021*SR))

# Soft bus saturation, conservative headroom, and click-safe loop edges.
mix=np.tanh(mix*1.30)/1.30
peak=np.max(np.abs(mix))
if peak>0:mix*=min(.88/peak,1.0)
fade_n=int(.012*SR); fade=np.linspace(0,1,fade_n,endpoint=False)
mix[:fade_n]*=fade[:,None]
mix[-fade_n:]*=fade[::-1,None]
full=np.tile(mix,(3,1))  # 3:50.4 at 100 BPM
full=np.clip(full,-.999,.999)
out=Path("growcrafter_deep_dub_loop.wav")
with wave.open(str(out),"wb") as wf:
 wf.setnchannels(2);wf.setsampwidth(2);wf.setframerate(SR)
 wf.writeframes((full*32767).astype("<i2").tobytes())
print(f"{out}: {len(full)/SR:.3f}s, {SR}Hz stereo, peak={np.max(np.abs(full)):.4f}")
