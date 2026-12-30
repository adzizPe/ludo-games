import {randomInt} from 'node:crypto';

export function game(count) {
  return {count, cpu:false, pos:Array(count*4).fill(-1), turn:0, pending:0, last:1, won:false};
}
const team = (g,i) => g.count===2 && i>=4 ? 2 : Math.floor(i/4);
const cell = (g,i,p) => (team(g,i)*11+p)%44;
const dest = (g,i) => g.pos[i]<0 ? 0 : g.pos[i]+g.pending;
export function choices(g) {
  return g.pos.flatMap((p,i)=> Math.floor(i/4)===g.turn &&
    (p<0 ? g.pending===6 : dest(g,i)<=47) ? [i] : []);
}
function advance(g, bonus=false) {
  if (!bonus && !g.won && g.pending!==6) g.turn=(g.turn+1)%g.count;
  g.pending=0;
}
function move(g,i) {
  const p=g.pos[i]=dest(g,i);
  let hit=false;
  if (p<=42 && ![0,9].includes(p%11)) {
    g.pos.forEach((q,j)=>{
      if(team(g,i)!==team(g,j) && q>=0 && q<=42 && cell(g,i,p)===cell(g,j,q)){
        g.pos[j]=-1;
        hit=true;
      }
    });
  }
  g.won=g.pos.slice(4*g.turn,4*g.turn+4).every(x=>x===47);
  advance(g,hit || p===47);
}
export function play(g,pawn,roll=()=>randomInt(1,7)){
  if(g.won)return null;
  if(g.pending){
    if(!choices(g).includes(pawn))return null;
    move(g,pawn);
    return {pawn};
  }
  if(pawn!==-1)return null;
  g.pending=g.last=roll();
  const legal=choices(g);
  const exact=legal.filter(i=>dest(g,i)===47);
  if(!legal.length)advance(g);
  else if(legal.length===1 && g.pos[legal[0]]>=0 &&
    g.pos.slice(4*g.turn,4*g.turn+4).filter(p=>p===47).length===3)move(g,legal[0]);
  else if(g.pending!==6 && exact.length===1)move(g,exact[0]);
  return {roll:g.last};
}
