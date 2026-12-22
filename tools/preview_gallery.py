"""Build an offline, self-contained HTML gallery after flutter test test/preview_ui.dart."""
import base64
import json
from pathlib import Path

root = Path('build')
labels = dict(intro='Splash', menu='Menu utama', mode='Pilih mode', settings='Pengaturan',
              help='Bantuan', board='Papan', duel='Dua pemain', dice='Lempar dadu', choose='Pilih pion',
              pause='Jeda', options='Pengaturan permainan', confirm='Konfirmasi', finished='Pion di finis',win='Kemenangan', daily='Absen harian',reward='Hadiah hari 14',update='Wajib update · simulasi',timer='Hitung mundur',burst='Bonus enam',from0='Dari biru',land='Mendarat di tengah',from1='Dari merah',from2='Dari emas',from3='Dari hijau',bubble1='Giliran merah',bubble2='Giliran emas',bubble3='Giliran hijau')


def embed(path):
    return 'data:image/' + path.suffix[1:] + ';base64,' + base64.b64encode(path.read_bytes()).decode()


def collect(folder):
    images = {f'{w}-{key}': embed(folder / f'{w}-{key}.png')
              for w in [320, 360, 412] for key in labels if (folder / f'{w}-{key}.png').exists()}
    images['frames'] = [embed(folder / f'360-roll-{i}.png') for i in range(23)]
    return images


current = collect(root / 'preview')
old = collect(root / 'preview-before-trophy')
archive = {k: v for k, v in old.items() if v != current[k]}
archive.update({k: None for k in current if k not in old})
refs = {p.stem: embed(p) for p in sorted(Path('assets/images').glob('*.webp'))}
refs.update({f'Pengaturan {i}': embed(p) for i, p in enumerate(sorted(Path('referensi').glob('*.webp')), 1)})
refs['Mask ikon'] = embed(root / 'preview/360-masks.png')
pop=embed(Path('assets/confetti-loop.webp'))
cup=embed(Path('assets/Piala.png'))
audio='data:audio/mpeg;base64,'+base64.b64encode(Path('docs/preview.mp3').read_bytes()).decode()
page = """<!doctype html><html lang="id"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ludo Games · Galeri Azurium</title>
<style>
body{margin:auto;max-width:1120px;padding:24px;background:#061936;color:#f1f8ff;font:16px system-ui}
small{letter-spacing:3px;color:#64ddff}h1{margin:8px 0}p{color:#b9d4ed}
section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(240px,100%),1fr));gap:20px}
#pair{grid-template-columns:1fr 1fr;max-width:740px;margin:auto;gap:12px}
figure{margin:0;text-align:center}img{width:100%;border-radius:16px;cursor:zoom-in}
figcaption{padding:12px;font-weight:700}button,select{background:#115ed2;color:white;border:1px solid #5bcaff;padding:11px 16px;border-radius:24px;font:inherit;margin:4px}
button{cursor:pointer}dialog{background:transparent;border:0;padding:0}dialog::backdrop{background:#000d}
dialog img{max-height:90vh;object-fit:contain;cursor:zoom-out}nav{text-align:center;margin:18px 0}
</style>
<small>AZURIUM DIGITAL STUDIO</small><h1>Ludo Games</h1>
<h2>Piala dan konfeti</h2>
<div style="background:#e7f0ff url('POP_URL') center/cover;width:min(100%,340px);border-radius:22px;text-align:center"><img src="CUP_URL" alt="Piala" style="width:auto;height:138px;margin:8px"></div>
<p>Musik menu, musik permainan, lalu efek suara dan pop kemenangan</p>
<audio controls preload="none" src="SOUND_URL"></audio>
<p>Lemparan dari kartu pemain ke tengah papan · Durasi 1.150 ms · Render Flutter Test</p>
<nav><button id="play">▶ Putar kedua lemparan</button><button id="still">Bandingkan pada 370 ms</button></nav>
<section id="pair"><figure><figcaption>Sebelumnya</figcaption><img id="a" alt="Dadu lama"></figure>
<figure><figcaption>Sekarang</figcaption><img id="b" alt="Dadu kecil"></figure></section>
<nav><input id="slider" aria-label="Bingkai lemparan" type="range" min="0" max="22" style="width:70%"></nav>
<h2>Semua layar</h2><p>Klik gambar untuk memperbesar. Animasi di atas memakai ukuran 360 × 640.</p>
<select id="size"><option value="320">320 × 480</option><option value="360" selected>360 × 640</option><option value="412">412 × 915</option></select>
<select id="version"><option>Sekarang</option><option>Sebelumnya</option></select>
<section id="screens"></section><h2>Gambar acuan dan ikon</h2><section id="refs"></section>
<dialog id="zoom"><img alt="Tampilan penuh"></dialog>
<script>
const [labels,now,delta,refs]=DATA,old={...now,...delta},el=id=>document.getElementById(id);
const card=(name,url)=>'<figure><figcaption>'+name+'</figcaption><img loading="lazy" alt="'+name+'" src="'+url+'"></figure>';
function gallery(){const data=el('version').selectedIndex?old:now;
el('screens').innerHTML=Object.entries(labels).filter(([key])=>data[el('size').value+'-'+key]).map(([key,name])=>card(name,data[el('size').value+'-'+key])).join('')}
el('size').onchange=el('version').onchange=gallery;gallery();
el('refs').innerHTML=Object.entries(refs).map(([name,url])=>card(name,url)).join('');
let timer;
function draw(i){el('slider').value=i??9;el('a').src=i==null?old['360-dice']:old.frames[i];el('b').src=i==null?now['360-dice']:now.frames[i]}
draw();el('play').onclick=()=>{clearInterval(timer);let i=0;draw(i);timer=setInterval(()=>{if(++i>=23)clearInterval(timer);else draw(i)},50)};
el('still').onclick=()=>{clearInterval(timer);draw()};el('slider').oninput=e=>{clearInterval(timer);draw(+e.target.value)};
document.onclick=e=>{if(el('zoom').open)el('zoom').close();else if(e.target.tagName==='IMG'){el('zoom').firstChild.src=e.target.src;el('zoom').showModal()}};
</script></html>"""
output = root / 'Galeri-Ludo.html'
output.write_text(page.replace('POP_URL',pop).replace('CUP_URL',cup).replace('SOUND_URL',audio).replace('=DATA,', '=' + json.dumps([labels, current, archive, refs]) + ','), encoding='utf-8')
print(output, output.stat().st_size)
