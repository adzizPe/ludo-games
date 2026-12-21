import 'package:flutter/material.dart';

const ink=Color(0xff092979);
const colors=[Color(0xff0582ff),Color(0xffff392c),Color(0xffffb500),Color(0xff10bd47)];
const names=['Biru','Merah','Emas','Hijau'];
const sky=Color(0xff0089ff);

BoxDecoration candy(Color c,{double radius=42,bool lit=false})=>BoxDecoration(
  borderRadius:BorderRadius.circular(radius),
  border:Border.all(color:lit?Colors.yellowAccent:Colors.white,width:lit?7:4),
  gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
    colors:[Color.lerp(c,Colors.white,.46)!,c,Color.lerp(c,ink,.3)!],stops:const [0,.45,1]),
  boxShadow:[BoxShadow(color:lit?Colors.yellowAccent:ink,blurRadius:lit?22:4,offset:const Offset(0,7))]);

class Die extends StatelessWidget {
  final int value;
  const Die(this.value,{super.key});
  @override Widget build(BuildContext context)=>Container(width:106,height:106,
    decoration:candy(const Color(0xfff7fcff),radius:24),
    child:Stack(children:[for(final n in const [
      <int>[],[4],[0,8],[0,4,8],[0,2,6,8],[0,2,4,6,8],[0,2,3,5,6,8]
    ][value])Align(alignment:Alignment((n%3-1)*.72,(n~/3-1)*.72),
      child:Container(width:20,height:20,decoration:const BoxDecoration(shape:BoxShape.circle,color:ink)))]));
}

class HeroArt extends CustomPainter {
  final int team;
  final bool lit;
  HeroArt(this.team,this.lit);
  @override void paint(Canvas c, Size size){
    c.scale(size.width/64,size.height/72);
    final paint=Paint()..isAntiAlias=true;
    final shirt=colors[team];
    final skin=const [Color(0xffffc28c),Color(0xffc97e51),Color(0xfff7b27c),Color(0xff995331)][team];
    void oval(double x,double y,double w,double h,Color col,[double line=0]){
      final r=Rect.fromCenter(center:Offset(x,y),width:w,height:h);
      paint.style=PaintingStyle.fill;
      c.drawOval(r,paint..color=col);
      if(line>0)c.drawOval(r,paint..color=ink..style=PaintingStyle.stroke..strokeWidth=line);
    }
    oval(32,64,56,13,lit?Colors.yellowAccent:const Color(0x77001959));
    if(lit)oval(32,34,63,68,Colors.yellowAccent);
    for(final x in [23.0,41.0])oval(x,60,16,12,ink);
    oval(32,48,34,26,shirt,3);
    oval(32,48,12,9,Colors.white);
    for(final x in [13.0,51.0])oval(x,49,10,12,skin,2);
    if(team.isOdd)for(final x in [11.0,53.0])oval(x,30,17,22,ink);
    oval(32,26,46,38,skin,3);
    oval(32,15,48,23,shirt,3);
    oval(32,5,10,7,ink);
    oval(32,19,51,9,shirt,2);
    oval(25,11,13,5,Colors.white);
    for(final x in [23.0,41.0]){
      oval(x,30,6,9,ink);
      oval(x-1,28,2,3,Colors.white);
    }
    c.drawArc(const Rect.fromLTWH(26,31,12,8),.2,2.74,false,
      paint..color=ink..style=PaintingStyle.stroke..strokeWidth=2);
  }
  @override bool shouldRepaint(HeroArt old)=>team!=old.team || lit!=old.lit;
}

// Jalur 13 x 13 pada gambar asli. Satu sisi diulang dengan rotasi 90 derajat.
Offset slot(int team,int piece,int p){
  const side=[Offset(1,5),Offset(2,5),Offset(3,5),Offset(4,5),
    Offset(5,4),Offset(5,3),Offset(5,2),Offset(5,1),Offset(5,0),Offset(6,0),Offset(7,0)];
  var rot=team;
  Offset xy;
  if(p<0){
    xy=Offset(1.25+1.5*(piece%2),1.25+1.5*(piece~/2));
  }else if(p<=42){
    xy=side[p%11];rot+=p~/11;
  }else{
    xy=Offset((p-42).toDouble(),6);
  }
  for(int k=0;k<rot%4;k++){xy=Offset(12-xy.dy,xy.dx);}
  return Offset(73+(xy.dx+.5)*58,534+(xy.dy+.5)*49.5);
}
