@echo off
title Capora Localhost Preview (Port 8080)
cd /d "%~dp0"
echo Starting Capora preview server at http://localhost:8080 ...
start "" "http://localhost:8080"
node -e "const h=require('http'),f=require('fs'),p=require('path'),r=p.resolve('capora/build/web'),m={'.html':'text/html','.js':'application/javascript','.css':'text/css','.json':'application/json','.png':'image/png','.wasm':'application/wasm','.ttf':'font/ttf','.otf':'font/otf','.svg':'image/svg+xml'};h.createServer((q,s)=>{let u=q.url.split('?')[0];if(u==='/')u='/index.html';let fp=p.join(r,u);if(!f.existsSync(fp))fp=p.join(r,'index.html');s.writeHead(200,{'Content-Type':m[p.extname(fp)]||'application/octet-stream'});f.createReadStream(fp).pipe(s);}).listen(8080,()=>console.log('Capora running at http://localhost:8080  (Press Ctrl+C to stop)'));"
pause
