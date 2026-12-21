class MatchState {
  final int count;
  final bool cpu;
  late final List<int> pos;
  int turn=0, pending=0, last=1;
  MatchState(this.count,this.cpu){
    if(count<2 || count>4) throw ArgumentError.value(count);pos=List.filled(count*4,-1);}
  MatchState.load(Map<String,dynamic> m):count=m['count'],cpu=m['cpu']{
    pos=List<int>.from(m['pos']);
    turn=m['turn']; pending=m['pending']; last=m['last'];
    if ((m['version'] ?? 1) != 1 || count<2 || count>4 ||
        turn<0 || turn>=count || pos.length!=4*count ||
        pos.any((x)=>x < -1 || x>47) || last<1 || last>6 ||
        pending<0 || pending>6 ||
        (pending!=0 && (pending!=last || choices.isEmpty)) ||
        List.generate(count,done).contains(4)) {
      throw const FormatException('Simpanan tidak valid');
    }
  }
  Map<String,dynamic> data()=>{'version':1,'count':count,'cpu':cpu,'turn':turn,
    'pos':pos,'pending':pending,'last':last};
  int team(int i)=>count==2 && i~/4==1 ? 2 : i~/4;
  bool get bot=>cpu && turn!=0;
  int done(int player)=>pos.skip(player*4).take(4).where((p)=>p==47).length;
  bool get won=>done(turn)==4;
  int cell(int i,int p)=>(team(i)*11+p)%44;
  int target(int i)=>pos[i]<0 ? 0 : pos[i]+pending;
  List<int> get choices=>[for(int i=turn*4;i<turn*4+4;i++)
    if(pending>0 && (pos[i]<0 ? pending==6 : target(i)<=47)) i];
  List<int> victims(int i,int p){
    final c=cell(i,p);
    if(p>42 || c%11==0 || c%11==9)return [];
    return [for(int j=0;j<pos.length;j++)
      if(j~/4!=i~/4 && pos[j]>=0 && pos[j]<=42 && cell(j,pos[j])==c) j];
  }
  int score(int i)=>target(i)+(target(i)==47?200:0)+
    victims(i,target(i)).length*100+(pos[i]<0?34:0);
  int best()=>choices.reduce((a,b)=>score(a)>=score(b)?a:b);
  void roll(int n){
    if(won || pending!=0 || n<1 || n>6)throw StateError('Dadu');
    pending=last=n;
    if(choices.isEmpty)advance();
  }
  void advance(){
    if(pending!=6 && !won) turn=(turn+1)%count;
    pending=0;
  }
  int move(int i){
    if(!choices.contains(i))throw StateError('Pion');
    pos[i]=target(i);
    final hits=victims(i,pos[i]);
    for(final j in hits){pos[j]=-1;}
    advance();
    return hits.length;
  }
}
