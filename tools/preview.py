"""Render the listening guide, outside the Flutter bundle."""
from pathlib import Path
import subprocess

def decode(path,limit):
    return subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-t',str(limit),
        '-ac','2','-ar','44100','-f','s16le','-af', 'afade=t=out:st=7.5:d=0.5' if limit==8 else 'anull','-'])

base=Path('assets/audio')
pcm=b''.join(decode(base/'bgm'/f'{name}.ogg',8) for name in ['terrace','table'])
for name in ['tap','dice0','dice1','dice2','step0','step1','step2','capture','six','finish','victory']:
    pcm+=bytes(44100)+decode(base/'sfx'/f'{name}.wav',4)
subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar','44100','-ac','2','-i','-',
                '-b:a','160k','docs/preview.mp3'],input=pcm,check=True)
