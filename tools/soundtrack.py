"""Synthesize tabletop sounds. Run from project root with NumPy, SciPy and FFmpeg."""
from pathlib import Path
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io.wavfile import write

R = 44100
rng = np.random.default_rng(712)
root = Path('assets/audio')
def time(d):
    return np.arange(round(R*d))/R

def noise(t, lo, hi):
    filt = butter(2, [lo,hi], btype='bandpass', fs=R, output='sos')
    return sosfilt(filt,rng.normal(size=len(t)))

def add(a, s, clip):
    i = round(s*R)
    np.add.at(a,(i+np.arange(len(clip)))%len(a),clip)

def knock(pitch=1, hard=1):
    t = time(.14)
    # Short plastic transient followed by resonances in the hollow board.
    tone = sum(amp*np.sin(2*np.pi*f*pitch*t)*np.exp(-t/tau)
               for f,amp,tau in [(244,.36,.024),(503,.54,.016),
                   (977,.27,.009),(2160,.26*hard,.006),(3781,.18*hard,.004)])
    return tone + noise(t,1400,11400)*np.exp(-t/.0024)*hard

def key(midi,d,kind):
    t = time(d)
    f = 440*2**((midi-69)/12)
    partials = {'wood':[(1,1,5),(3.99,.29,15),(9.17,.12,24)],
                'pluck':[(1,1,4),(2.002,.39,6),(3,.15,9),(4.02,.1,14)],
                'bell':[(1,1,4),(2.01,.22,6),(2.76,.2,9),(5.42,.07,9)]}
    y = sum(v*np.cos(2*np.pi*f*k*t)*np.exp(-dec*t/d) for k,v,dec in partials[kind])
    return y*np.minimum(t/.003,1)*np.clip((d-t)/.04,0,1)

def export(name,a,bgm=False):
    a = a - a.mean()
    if bgm:
        a = a+.085*np.roll(a,round(.183*R),axis=0)+.045*np.roll(a,round(.337*R),axis=0)
    a = (.80*a/np.max(abs(a))).astype('<f4')
    if bgm:
        subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(R),
          '-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','4',str(root/'bgm'/f'{name}.ogg')],
          input=a.tobytes(),check=True)
    else:
        write(root/'sfx'/f'{name}.wav',R,(a*32767).astype('<i2'))

for n in range(3):
    a = time(.61)*0
    for j,s in enumerate([.005,.096,.173,.236,.292,.343,.385,.421,.451,.476]):
        add(a,s+rng.uniform(-.004,.004),knock(rng.uniform(.92,1.23),1.45)*(.85**j))
    a += noise(a,370,4100)*.08*np.sin(np.linspace(0,np.pi,len(a)))**2
    export('dice'+str(n),a)
    export('step'+str(n),knock(.76+.074*n,.32))
a=time(.22)*0
add(a,0,knock(1.7,.7))
add(a,.049,knock(1.45,.54)*.47)
export('tap',a)
a=time(.54)*0
add(a,0,knock(.88,1.6))
add(a,.036,knock(.63,1))
a+=noise(a,450,2300)*.24*np.exp(-((a*0+time(.54)-.15)/.081)**2)
add(a,.38,knock(.57,.32)*.6)
export('capture',a)
for name,notes,dt in [('finish',[72,76,79,84],.095),('six',[76,83],.09),
                      ('victory',[60,64,67,72,71,74,76,79,84],.142)]:
    a=time(dt*len(notes)+.89)*0
    for i,n in enumerate(notes):
        add(a,i*dt,key(n,.82,'bell')*.7+key(n-12,.82,'wood'))
    if name=='victory':
        for n in [48,55,64,67]:
            add(a,8*dt,.58*key(n,1,'pluck'))
    export(name,a)

# Two related arrangements in C major, eight bars each.
for name,beat in [('terrace',.6),('table',.75)]:
    a=np.zeros((round(32*beat*R),2))
    def note(at,n,d,kind,v,pan):
        y=key(n,d*beat,kind)*v
        add(a,at*beat,y[:,None]*np.sqrt([1-pan,pan]))
    chords=[(48,64,67,71),(45,60,64,67),(41,57,60,64),(43,59,62,69),
            (40,55,59,62),(45,60,64,67),(38,57,60,65),(43,59,62,65)]
    melody=[[76,79,83,81],[79,76,72],[69,72,76,79],[74,71],
            [67,71,74,76],[79,76,72],[74,77,81,79],[74,71,72]]
    for bar,ch in enumerate(chords):
        b=bar*4
        note(b,ch[0],2.1,'pluck',.43,.5)
        note(b+2,ch[0]+7,1.5,'pluck',.27,.5)
        for j,k in enumerate([1,2,3,2,1,3]):
            note(b+[0,.56,1.5,2,2.56,3.5][j],ch[k],1.42,'pluck',.19,.26+.42*(j%2))
        for j,n in enumerate(melody[bar]):
            if name=='table' and j%2:continue
            note(b+[.06,.8,1.56,2.55][j],n,1.78,'wood',.38,.55)
        for j in range(8):
            t=time(.11)
            y=noise(t,5100,11900)*np.exp(-t/.025)*(.034 if j%2 else .018)
            add(a,(b+.5*j+.03*(j%2))*beat,y[:,None]*[.6,1])
        if name=='terrace':
            for j in [1,3]:
                add(a,(b+j)*beat,knock(.6,.19)[:,None]*[.082,.065])
    export(name,a,True)
