"""Verify Android metadata and list compressed payloads in split release APKs."""
from collections import Counter
from hashlib import sha256
import os
from pathlib import Path
import re
import subprocess
from zipfile import ZipFile


def find_aapt():
    sdk = Path(os.environ.get('ANDROID_HOME') or os.environ['ANDROID_SDK_ROOT'])
    builds = [p for p in (sdk / 'build-tools').iterdir()
              if re.fullmatch(r'\d+\.\d+\.\d+', p.name)]
    newest = max(builds, key=lambda p: tuple(map(int, p.name.split('.'))))
    return newest / ('aapt.exe' if os.name == 'nt' else 'aapt')


def group(name):
    if name.endswith('/libflutter.so'):
        return 'engine'
    if name.endswith('/libapp.so'):
        return 'Dart AOT'
    if name.startswith('lib/'):
        return 'native'
    if name.endswith('.dex'):
        return 'DEX'
    if name.startswith('res/') or name.endswith('.arsc'):
        return 'resources'
    if name.endswith(('.ogg', '.wav', '.mp3')):
        return 'audio'
    if name.endswith('.webp'):
        return 'images'
    if name.endswith(('.ttf', '.otf')):
        return 'fonts'
    return 'other'


def inspect(apk, abi):
    info = subprocess.check_output([find_aapt(), 'dump', 'badging', apk]).decode('utf8')
    for text in ("package: name='com.games.ludogames'", "application-label:'Ludo Games'",
                 "launchable-activity: name='com.games.ludogames.MainActivity'",
                 "sdkVersion:'24'"):
        if text not in info:
            raise ValueError(f'{apk}: missing {text}')
    permissions = [line for line in info.splitlines() if line.startswith('uses-permission')]
    if not any('android.permission.INTERNET' in line for line in permissions):
        raise ValueError('Missing AdMob network permission')
    if any(p in line for line in permissions for p in
           ('ACCESS_FINE_LOCATION', 'ACCESS_COARSE_LOCATION', 'READ_CONTACTS', 'RECORD_AUDIO')):
        raise ValueError('Unexpected sensitive permission')
    totals = Counter()
    with ZipFile(apk) as archive:
        abis = set()
        for entry in archive.infolist():
            name = entry.filename
            if name.startswith('lib/'):
                abis.add(name.split('/')[1])
            if name.endswith(('.mp4', '.jks', '.keystore')) or '/referensi/' in name:
                raise ValueError(f'Unexpected file: {name}')
            totals[group(name)] += entry.compress_size
        if abis != {abi}:
            raise ValueError(f'{apk}: unexpected ABIs {abis}')
        base = 'assets/flutter_assets/'
        ui = Path('packages/azurium_ui/assets')
        assets = [p for p in ui.rglob('*') if p.is_file()]
        assets.extend(Path(f'assets/images/{name}.webp') for name in ['splash', 'menu'])
        assets.extend(map(Path, ['assets/Piala.png','assets/confetti-loop.webp',
                                'assets/audio/bgm/bgm.mp3','assets/audio/sfx/confetti-pop-sound.mp3']))
        cues = 'click finish six step0 step1 step2'.split()
        assets.extend(Path(f'assets/audio/sfx/{cue}.wav') for cue in cues)
        for asset in assets:
            if archive.read(base + asset.as_posix()) != asset.read_bytes():
                raise ValueError(f'Asset mismatch: {asset}')
        for name in archive.namelist():
            if name.endswith('master.png') or (name.startswith(base + 'assets/images/')
                                                and Path(name[len(base):]) not in assets):
                raise ValueError(f'Obsolete image: {name}')
            if name.startswith(base + 'assets/audio/') and Path(name[len(base):]) not in assets:
                raise ValueError(f'Unexpected clip: {name}')
        for density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']:
            icon = Path(f'mipmap-{density}/ic_launcher.png')
            if ((Path('android/app/src/main/res') / icon).read_bytes() !=
                    (Path('packages/azurium_ui/launcher/res') / icon).read_bytes()):
                raise ValueError(f'Wrong launcher: {icon}')
    totals['container'] = apk.stat().st_size - sum(totals.values())
    print(apk, sha256(apk.read_bytes()).hexdigest())
    print('com.games.ludogames / Ludo Games / API 24', permissions)
    print(dict(totals))


if __name__ == '__main__':
    for architecture in ('arm64-v8a', 'armeabi-v7a', 'x86_64'):
        inspect(Path('build/app/outputs/flutter-apk') / f'app-{architecture}-release.apk',
                architecture)
