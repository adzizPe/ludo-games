"""Render the listening guide, outside the Flutter bundle."""
from pathlib import Path
import subprocess

def decode(path,limit,gain=1):
    return subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-t',str(limit),
        '-ac','2','-ar','44100','-f','s16le','-af', f'volume={gain},afade=t=out:st=7.5:d=0.5' if limit==8 else f'volume={gain}','-'])

base=Path('assets/audio')
pcm=b''.join(decode(base/'bgm'/'bgm.mp3',8,gain) for gain in [.64,.16])
for name in ['click','step0','step1','step2','six','finish']:
    pcm+=bytes(44100)+decode(base/'sfx'/f'{name}.wav',4,.64)
pcm+=bytes(44100)+decode(base/'sfx'/'confetti-pop-sound.mp3',4)
subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar','44100','-ac','2','-i','-',
                '-b:a','160k','docs/preview.mp3'],input=pcm,check=True)
