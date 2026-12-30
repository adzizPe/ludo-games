import test from 'node:test';
import assert from 'node:assert/strict';
import {once} from 'node:events';
import {createServer} from 'node:http';
import {io} from 'socket.io-client';
import {rooms} from './rooms.js';
import {game,play} from './game.js';

test('capture, safe squares, exact finish, six and winner',()=>{
  for(const n of [0,1,9]){
    const g=game(4);
    g.pos[0]=10+n;g.pos[4]=n;
    play(g,-1,()=>1);
    play(g,0);
    assert.equal(g.pos[4],n===1?-1:n);
    assert.equal(g.turn,n===1?0:1);
  }
  const g=game(2);
  g.pos.splice(0,4,47,47,47,41);
  play(g,-1,()=>6);
  assert.equal(g.pos[3],47);
  assert(g.won);
  const h=game(2);
  h.pos.splice(0,2,46,0);
  play(h,-1,()=>1);
  assert.equal(h.pos[0],47);
  assert.equal(h.turn,0);
  const last=game(2);
  last.pos.splice(0,4,47,47,47,0);
  play(last,-1,()=>4);
  assert.equal(last.pos[3],4);
  assert.equal(last.turn,1);
  assert.equal(last.pending,0);
});

async function setup(t,turnMs=30000){
 const http=createServer();
 const server=rooms(http,{turnMs});
 http.listen(0,'127.0.0.1');
 await once(http,'listening');
 const clients=[];
 t.after(()=>{for(const c of clients)c.close();server.close();});
 return ()=>{
   const c=io('http://127.0.0.1:'+http.address().port,{transports:['websocket'],forceNew:true});
   clients.push(c);
   return c;
 };
}
test('private room, authority, duplicate requests, reconnect and leave',{timeout:4000},async t=>{
 const client=await setup(t);
 const a=client(),b=client();
 a.emit('enter',{mode:'create',count:2});
 const [ticket]=await once(a,'ticket');
 assert.match(ticket.code,/^\d{6}$/);
 b.emit('enter',{mode:'join',code:ticket.code});
 const [start]=await once(b,'table');
 assert.equal(start.seat,1);
 b.emit('play',{rev:0,pawn:-1});
 b.emit('pingTime');
 await once(b,'pongTime');
 const update=once(b,'table');
 a.emit('play',{rev:0,pawn:-1});
 a.emit('play',{rev:0,pawn:-1});
 const [next]=await update;
 assert.equal(next.rev,1);
 assert(next.event.roll>=1&&next.event.roll<=6);
 a.close();
 const [away]=await once(b,'table');
 assert(away.away);
 const c=client();
 c.emit('enter',{mode:'resume',...ticket});
 const [state]=await once(c,'table');
 assert.deepEqual(state.game,next.game);
 assert.equal(state.seat,0);
 c.emit('leave');
 await once(b,'ended');
});
for(const count of [2,3,4])test('quick '+count+' players and timeout',{timeout:4000},async t=>{
 const client=await setup(t,80);
 let last;
 for(let i=0;i<count;i++){
   last=client();
   last.emit('enter',{mode:'quick',count});
   const [state]=await once(last,'table');
   assert.equal(state.joined,i+1);
 }
 const [auto]=await once(last,'table');
 assert.equal(auto.rev,1);
});
