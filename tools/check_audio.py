"""Check the decoded waveform of all runtime assets with Python and FFmpeg."""
from pathlib import Path
from array import array
import subprocess, json, math

cues='click tap dice0 dice1 dice2 step0 step1 step2 capture six finish victory open close defeat'.split()
expected={f'sfx/{name}.wav' for name in cues}|{'bgm/bgm.mp3','sfx/confetti-pop-sound.mp3'}
root=Path('assets/audio')
assert {p.relative_to(root).as_posix() for p in root.glob('*/*')}==expected
ui=Path('packages/azurium_ui/assets/audio/sfx/ui')
for folder,files in [(root,expected), (ui,{'click.wav','roll.wav'})]:
  seen=set()
  for name in sorted(files):
    path=str(folder/name)
    info=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-of','json',path]))['streams'][0]
    channels=2 if name.endswith('.mp3') or name=='sfx/click.wav' else 1
    rate=48000 if name=='sfx/confetti-pop-sound.mp3' else 44100
    assert info['channels']==channels and int(info['sample_rate'])==rate,name
    data=subprocess.check_output(['ffmpeg','-v','error','-i',path,'-f','f32le','-'])
    assert data not in seen,name
    seen.add(data)
    samples=array('f',data)
    peak=max(map(abs,samples))
    rms=math.sqrt(sum(x*x for x in samples)/len(samples))
    duration=len(samples)/rate/channels
    limit=1.0/.64 if name=='bgm/bgm.mp3' else 1
    assert .1<peak<limit and rms>.005 and duration>.08,name
    print(name,round(duration,3),round(peak,3),round(rms,3))
