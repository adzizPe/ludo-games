import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/audio/game_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/gameplay/domain/rules.dart';
import 'features/gameplay/presentation/art.dart';

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
 runApp(MaterialApp(debugShowCheckedModeBanner:false,home:Game(await SharedPreferences.getInstance())));
}
class Game extends StatefulWidget{
 final SharedPreferences prefs;
 final GameAudio? audio;
 final Random? random;
 const Game(this.prefs,{this.audio,this.random,super.key});
 @override State<Game> createState()=>_Game();
}
class _Game extends State<Game> with WidgetsBindingObserver{
 late final GameAudio audio=widget.audio??TableAudio();
 late final Random rng=widget.random??Random();
 final cosmetic=Random();
 SharedPreferences get db=>widget.prefs;
 MatchState g=MatchState(2,false);
 bool splash=true,playing=false,music=true,sound=true,busy=false,paused=false;
 int count=2,face=1,moving=-1,step=-1;
 String panel='',hint='';
 bool get saved=>db.containsKey('match');
 Future<void> wait(int ms)=>Future.delayed(Duration(milliseconds:ms));
 @override void initState(){
  super.initState();
  WidgetsBinding.instance.addObserver(this);
  count=db.getInt('players')??2;
  if(count<2||count>4)count=2;
  music=db.getBool('music')??true;
  sound=db.getBool('sound')??true;
  wait(1700).then((_){if(mounted){setState(()=>splash=false);syncMusic();}});
 }
 void syncMusic(){
  audio.scene(!music||paused||splash?null:playing?'table':'terrace');
 }
 void effect(String name){
  if(sound&&!paused)audio.play(name);
 }
 @override void didChangeAppLifecycleState(AppLifecycleState state){
  paused=state!=AppLifecycleState.resumed;
  if(paused)audio.silence();
  syncMusic();bot();
 }
 @override void dispose(){
  WidgetsBinding.instance.removeObserver(this);
  audio.dispose();super.dispose();
 }
 void save(){
  if(g.won){db.remove('match');}else{db.setString('match',jsonEncode(g.data()));}
 }
 void start(bool cpu,{bool resume=false}){
  MatchState next;
  try{
   next=resume?MatchState.load(jsonDecode(db.getString('match')!)):MatchState(count,cpu);
  }catch(_){
   open('invalid');
   return;
  }
  setState((){
   g=next;
   playing=true;panel='';face=g.last;hint='';count=g.count;
  });
  syncMusic();save();bot();
 }
 void ask(bool cpu){
  if(saved){open(cpu?'cpu':'local');}else{start(cpu);}
 }
 void open(String s){
  if(busy)return;
  setState(()=>panel=s);bot();
 }
 void leave(){
  if(!busy){setState((){playing=false;panel='';});syncMusic();}
 }
 void back(){
  if(busy||splash)return;
  if(panel=='help'){open('settings');}
  else if(panel=='win'){leave();}
  else if(panel!=''){open('');}
  else if(playing){leave();}
  else{open('exit');}
 }
 void bot(){
  if(!mounted||paused||busy||!playing||panel!=''||!g.bot||g.won)return;
  if(g.pending==0){roll();}else{move(g.best());}
 }
 void human(){if(!g.bot&&!busy&&g.pending==0)roll();}
 Future<void> roll() async{
  setState((){busy=true;hint='Dadu berputar…';});
  if(g.bot)await wait(480);
  if(!mounted)return;
  final result=1+rng.nextInt(6);
  effect('dice');
  for(int t=0;t<7;t++){
   setState(()=>face=t==6?result:1+cosmetic.nextInt(6));
   await wait(74);
   if(!mounted)return;
  }
  g.roll(face);save();
  setState(()=>hint=g.pending==0?'$face • Tidak ada langkah':'Dadu $face');
  await wait(g.pending==0?850:380);
  if(!mounted)return;
  setState((){busy=false;hint='';});bot();
 }
 Future<void> move(int i) async{
  if(busy||!g.choices.contains(i))return;
  final dest=g.target(i);
  setState((){busy=true;moving=i;step=g.pos[i];hint='Pion melangkah';});
  while(step<dest){
   setState(()=>step++);effect('step');
   await wait(165);if(!mounted)return;
  }
  final hits=g.move(i);save();
  setState((){
   moving=-1;
   hint=hits>0?'Kena! $hits pion pulang':dest==47?'Masuk finis!':face==6?'Enam! Lempar lagi':'';
   if(g.won)panel='win';
  });
  if(g.won){effect('victory');}
  else if(hint.isNotEmpty){effect(hits>0?'capture':dest==47?'finish':'six');await wait(760);}
  if(!mounted)return;
  setState((){hint='';busy=false;});bot();
 }
 Widget label(String s,[double size=44,Color color=Colors.white])=>FittedBox(
  fit:BoxFit.scaleDown,child:Text(s,textAlign:TextAlign.center,style:TextStyle(
   fontSize:size,fontWeight:FontWeight.w900,color:color,
   shadows:color==Colors.white?const [Shadow(color:ink,offset:Offset(0,3),blurRadius:4)]:null)));
 Widget at(double x,double y,double w,double h,Widget child)=>Positioned(left:x,top:y,width:w,height:h,child:child);
 Widget tap(String title,VoidCallback fn,[Widget? child])=>Semantics(
  key:ValueKey('action-$title'),button:true,label:title,child:GestureDetector(behavior:HitTestBehavior.opaque,
   onTap:(){effect('tap');fn();},child:child??const SizedBox.expand()));
 Widget button(String title,Color color,VoidCallback fn)=>Padding(
  padding:const EdgeInsets.symmetric(vertical:12,horizontal:10),
  child:tap(title,fn,Container(height:104,alignment:Alignment.center,
   decoration:candy(color,radius:56),child:label(title,48))));
 Widget art(String name)=>Image.asset('assets/images/$name.webp',fit:BoxFit.fill,gaplessPlayback:true);
 List<Widget> menu()=>[
  Positioned.fill(child:art('menu')),
  at(760,0,140,150,tap('Pengaturan',()=>open('settings'))),
  at(148,840,604,155,tap(saved?'Lanjutkan':'Mulai',(){
   if(saved){start(false,resume:true);}else{open('mode');}
  },saved?null:Container(decoration:candy(const Color(0xff51cd00),radius:80),
   alignment:Alignment.center,child:label('▶   Mulai',66)))),
  at(148,1008,604,142,tap('Vs Komputer',()=>ask(true))),
  at(148,1156,604,142,tap('Main Online',()=>open('online'))),
  at(148,1304,604,144,tap('Mabar',()=>ask(false))),
 ];
 Widget card(int t){
  final player=g.count==2?t~/2:t;
  final active=player==g.turn;
  final empty=g.count==2?t.isOdd:t>=g.count;
  final who=g.cpu&&player>0?'Bot':'Pemain';
  return at(t==0||t==3?10:502,t<2?315:1204,398,206,Container(padding:const EdgeInsets.all(13),
   decoration:candy(empty?ink:colors[t],lit:active&&!empty,radius:34),
   child:empty?Center(child:label(t==1?'DUEL':g.count.toString()+' PEMAIN')):Row(children:[
    Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
     label('$who '+(player+1).toString(),39),
     Row(mainAxisAlignment:MainAxisAlignment.center,children:[
      CustomPaint(size:const Size(68,80),painter:HeroArt(t,false)),
      label(g.done(player).toString()+'/4',46)
     ])
    ])),
    if(active)tap('Lempar dadu',human,Die(face))
    else const Icon(Icons.home_rounded,size:85,color:Colors.white)
   ])));
 }
 List<Widget> pieces(){
  final groups=<Offset,List<int>>{};
  for(int i=0;i<g.pos.length;i++){
   final p=moving==i?step:g.pos[i];
   if(p==47)continue;
   groups.putIfAbsent(slot(g.team(i),i%4,p),()=>[]).add(i);
  }
  final result=<Widget>[];
  for(final e in groups.entries){
   final ids=e.value;
   for(final i in ids){
    final can=!busy&&!g.bot&&g.choices.contains(i);
    final k=ids.indexOf(i);
    final w=ids.length==1?(g.pos[i]<0&&moving!=i?74.0:54.0):39.0;
    final dx=ids.length==1?0.0:(k%2-.5)*28;
    final dy=ids.length<=2?0.0:(k~/2-.5)*21;
    final avatar=CustomPaint(painter:HeroArt(g.team(i),can));
    result.add(AnimatedPositioned(key:ValueKey(i),duration:const Duration(milliseconds:135),
     curve:Curves.easeOut,left:e.key.dx+dx-w/2,top:e.key.dy+dy-w*.72,
     width:w,height:w*1.13,child:can?tap('Pion $i',()=>move(i),avatar):IgnorePointer(child:avatar)));
   }
  }
  return result;
 }
 List<Widget> board(){
  final status=hint.isNotEmpty?hint:g.bot?'Giliran komputer':g.pending>0?'Pilih pion bercahaya':names[g.team(g.turn*4)]+' • Lempar dadu';
  return [
   Positioned.fill(child:art('game')),
   at(0,0,160,160,tap('Kembali',leave)),
   at(740,0,160,160,tap('Pengaturan',()=>open('settings'))),
   for(int t=0;t<4;t++)card(t),
   ...pieces(),
   at(170,1431,560,110,tap(status,human,Container(padding:const EdgeInsets.all(14),
    decoration:candy(ink,radius:60),alignment:Alignment.center,child:label(status,42)))),
   if(!busy&&!g.bot&&g.pending!=0)
    at(150,1538,600,60,Row(children:[
     for(final i in g.choices)Expanded(child:tap('Pintasan pion $i',()=>move(i),
      Container(margin:const EdgeInsets.symmetric(horizontal:6),decoration:candy(colors[g.team(i)]),
       alignment:Alignment.center,child:label('P'+(i%4+1).toString(),32))))
    ]))
  ];
 }
 Widget toggle(String title,bool on,VoidCallback action)=>Row(children:[
  Expanded(child:label(title,44,ink)),
  SizedBox(width:235,child:button(on?'ON':'OFF',on?colors[3]:ink,action))
 ]);
 Widget dialog(){
  const titles={'invalid':'Gagal memuat','mode':'Pilih mode','settings':'Pengaturan','help':'Cara bermain',
   'online':'Main Online','win':'Selamat!','exit':'Keluar game?',
   'cpu':'Ganti permainan?','local':'Ganti permainan?','reset':'Ulang dari awal?'};
  final green=colors[3],red=colors[1];
  return ColoredBox(color:const Color(0x99001950),child:Center(child:Container(
   width:770,padding:const EdgeInsets.all(32),
   decoration:BoxDecoration(color:const Color(0xffeef5ff),borderRadius:BorderRadius.circular(70),
    border:Border.all(color:sky,width:15),boxShadow:const [BoxShadow(color:ink,blurRadius:16,offset:Offset(0,15))]),
   child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[
     Expanded(child:Container(height:114,alignment:Alignment.center,decoration:candy(sky),child:label(titles[panel]!,52))),
     SizedBox(width:126,child:button('×',red,back))
    ]),
    const SizedBox(height:32),
    if(panel=='settings'||panel=='mode')...[
     if(panel=='settings')...[
      toggle('♫  Musik',music,(){setState(()=>music=!music);db.setBool('music',music);syncMusic();}),
      toggle('Efek suara',sound,(){setState(()=>sound=!sound);db.setBool('sound',sound);if(!sound)audio.silence();}),
     ],
     label(playing?'Jumlah pemain saat reset':'Jumlah pemain',40,ink),
     Row(children:[for(int n=2;n<=4;n++)Expanded(child:button('${n}P',n==count?sky:ink,(){
      setState(()=>count=n);db.setInt('players',n);
     }))]),
     if(panel=='settings')...[
      if(playing)button('Reset',green,()=>open('reset')),
      button('Bantuan',sky,()=>open('help')),
      button(playing?'Simpan & keluar':'Keluar',red,playing?leave:()=>open('exit')),
     ],
    ],
    if(panel=='invalid')label('Simpanan rusak atau tidak kompatibel.\nPilih permainan baru dari menu.\nData lama tetap ada sampai diganti.',36,ink),
    if(panel=='online')label('Server online belum tersedia.\nMain bergantian di satu HP, yuk!',38,ink),
    if(panel=='online'||panel=='mode')...[
     button('Vs Komputer',sky,()=>ask(true)),
     button('Mabar satu HP',green,()=>ask(false))
    ],
    if(panel=='help')...[
     label('Ketuk dadu atau tombol bawah.\nAngka 6 mengeluarkan pion\ndan memberi giliran tambahan.\n\nPilih pion bercahaya atau P1–P4.\nPion bergerak searah jarum jam.\nKirim lawan pulang dengan\nmendarat di petaknya.\nBintang dan petak awal aman.\n\nCapai segitiga tengah dengan\nangka pas untuk keempat pion.',39,ink),
     button('Mengerti',green,back)
    ],
    if(panel=='win')...[
     const Icon(Icons.emoji_events_rounded,color:Colors.amber,size:200),
     label(names[g.team(g.turn*4)]+' menang!',62,ink),
     button('Main lagi',green,()=>start(g.cpu)),button('Menu',sky,leave)
    ],
    if(['cpu','local','reset'].contains(panel))...[
     label('Progres sebelumnya akan diganti.',38,ink),
     button('Mulai baru',green,()=>start(panel=='reset'?g.cpu:panel=='cpu')),
     button('Batal',red,back)
    ],
    if(panel=='exit')...[
     button('Keluar',red,()=>SystemNavigator.pop()),button('Kembali',green,back)
    ]
   ]))));
 }
 @override Widget build(BuildContext context)=>PopScope<Object?>(
  canPop:false,onPopInvokedWithResult:(didPop,result){if(!didPop)back();},
  child:Scaffold(backgroundColor:ink,body:SafeArea(child:Center(child:FittedBox(
   fit:BoxFit.contain,child:SizedBox(width:900,height:1600,child:MediaQuery(
    data:MediaQuery.of(context).copyWith(textScaler:TextScaler.noScaling),
    child:Stack(children:[
     if(splash)...[
      Positioned.fill(child:art('splash')),
      at(255,1415,406,26,ClipRRect(borderRadius:BorderRadius.circular(14),
       child:TweenAnimationBuilder<double>(tween:Tween(begin:0.0,end:1.0),duration:const Duration(milliseconds:1600),
        builder:(_,v,child)=>LinearProgressIndicator(value:v,color:Colors.cyanAccent,backgroundColor:ink))))
     ]else ... (playing?board():menu()),
     if(panel!='')Positioned.fill(child:dialog())
    ])
   ))
  )))));
}
