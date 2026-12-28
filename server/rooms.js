import {Server} from 'socket.io';
import {randomInt,randomUUID} from 'node:crypto';
import {choices,game,play} from './game.js';

export function rooms(http,{turnMs=30000,grace=60000,limit=60}={}){
  const io=new Server(http,{transports:['websocket'],maxHttpBufferSize:4096});
  const all=new Map();
  function close(r,reason){
    clearTimeout(r.timer);
    all.delete(r.code);
    for(const p of r.seats){
      clearTimeout(p.timer);
      if(p.socket){p.socket.data.room=null;p.socket.emit('ended',reason);}
    }
  }
  function send(r,event=null){
    for(const [seat,p] of r.seats.entries()){
      p.socket?.emit('table',{seat,code:r.code,count:r.count,joined:r.seats.length,
        rev:r.rev,game:r.game,event,left:Math.max(0,r.deadline-Date.now()),
        away:r.seats.some(x=>!x.socket)});
    }
  }
  function schedule(r){
    clearTimeout(r.timer);
    if(r.game.won){
      r.timer=setTimeout(()=>close(r,'Pertandingan selesai'),120000);
      return;
    }
    r.deadline=Date.now()+turnMs;
    r.timer=setTimeout(()=>action(r,r.game.pending?choices(r.game)[0]:-1),turnMs);
  }
  function action(r,pawn){
    const event=play(r.game,pawn);
    if(!event)return;
    r.rev++;
    schedule(r);
    send(r,event);
  }
  io.on('connection',s=>{
    let budget=limit,windowStart=Date.now();
    s.use((_,next)=>{
      if(Date.now()-windowStart>=10000){budget=limit;windowStart=Date.now();}
      if(--budget<0){s.disconnect(true);return;}
      next();
    });
    const fail=()=>s.emit('ended','Room tidak tersedia atau sesi sudah berakhir.');
    s.on('pingTime',()=>s.emit('pongTime'));
    s.on('enter',data=>{
      if(s.data.room || !data)return;
      const {mode,code,count,token}=data;
      let r=all.get(code);
      let p;
      if(mode==='resume'){
        p=r?.seats.find(x=>x.token===token);
        if(!p)return fail();
        clearTimeout(p.timer);
        if(p.socket){p.socket.data.room=null;p.socket.disconnect(true);}
      }else{
        if(mode==='quick'||mode==='create'){
          if(![2,3,4].includes(count))return fail();
          r=mode==='quick' && [...all.values()].find(x=>x.quick&&!x.game&&x.count===count);
          if(!r){
            if(all.size>=2000)return fail();
            let id;
            do{id=String(randomInt(100000,1000000));}while(all.has(id));
            r={code:id,quick:mode==='quick',count,seats:[],rev:0,deadline:0,game:null};
            all.set(id,r);
            r.timer=setTimeout(()=>close(r,'Waktu tunggu habis.'),300000);
          }
        }else if(mode!=='join'||!r||r.quick||r.game)return fail();
        p={token:randomUUID()};
        r.seats.push(p);
      }
      s.data.room=r;
      p.socket=s;
      s.emit('ticket',{token:p.token,code:r.code});
      if(!r.game&&r.seats.length===r.count){
        r.game=game(r.count);
        schedule(r);
      }
      send(r);
    });
    s.on('play',data=>{
      const r=s.data.room;
      if(r?.game && data?.rev===r.rev && r.seats[r.game.turn].socket===s)
        action(r,data.pawn);
    });
    function detach(left){
      const r=s.data.room;
      if(!r)return;
      s.data.room=null;
      const p=r.seats.find(x=>x.socket===s);
      p.socket=null;
      if(r.game?.won)return;
      if(!r.game){
        r.seats.splice(r.seats.indexOf(p),1);
        if(!r.seats.length)return close(r,'Batal');
      }else if(left)return close(r,'Pemain keluar. Pertandingan berakhir.');
      else p.timer=setTimeout(()=>close(r,'Koneksi pemain terputus.'),grace);
      send(r);
    }
    s.on('leave',()=>detach(true));
    s.on('disconnect',()=>detach(false));
  });
  http.on('close',()=>{for(const r of all.values())close(r,'Server berhenti');});
  return io;
}
