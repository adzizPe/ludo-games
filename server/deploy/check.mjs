import {io} from 'socket.io-client';
const socket=io('https://129.226.88.24',{transports:['websocket'],reconnection:false,timeout:7000});
const timer=setTimeout(()=>finish('Timeout'),10000);
function finish(error){
 clearTimeout(timer);
 socket.close();
 if(error){console.error(error);process.exitCode=1;}
 else console.log('WebSocket OK');
}
socket.on('connect_error',err=>finish(err.message));
socket.once('connect',()=>socket.emit('pingTime'));
socket.once('pongTime',()=>finish());
