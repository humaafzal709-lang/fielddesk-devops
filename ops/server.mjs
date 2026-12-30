import http from 'node:http';
import {readFile} from 'node:fs/promises';
const types={'index.html':'text/html','app.mjs':'text/javascript','model.mjs':'text/javascript','style.css':'text/css','health.json':'application/json'};
http.createServer(async(req,res)=>{
  const name=new URL(req.url,'http://localhost').pathname.slice(1)||'index.html';
  if (!Object.hasOwn(types,name)) {res.writeHead(404).end();return;}
  try {const data=await readFile(new URL('../dist/'+name,import.meta.url));res.writeHead(200,{'Content-Type':types[name]}).end(data);console.log(req.method,name,200);}
  catch {res.writeHead(503).end('Build unavailable');}
}).listen(Number(process.env.PORT||8080),'0.0.0.0');
