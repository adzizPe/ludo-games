import {createServer} from 'node:http';
import {rooms} from './rooms.js';
const http=createServer((req,res)=>res.end('Ludo Games v1'));
rooms(http,process.env.NODE_ENV==='test'&&process.env.PORT==='0'?{limit:10000}:{});
http.listen(Number(process.env.PORT||3030),process.env.HOST||'127.0.0.1',()=>console.log('Ludo Games',http.address()));
