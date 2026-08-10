const http = require('http');
const fs = require('fs');
const path = require('path');

const raiz = 'C:/Users/adria/Documents/Gastovoz/flutter_web_build';

const tipos = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.wasm': 'application/wasm',
  '.ico': 'image/x-icon',
  '.otf': 'font/otf',
};

const servidor = http.createServer((req, res) => {
  let ruta = req.url.split('?')[0];
  if (ruta === '/') ruta = '/index.html';

  let archivo = path.join(raiz, ruta);
  if (!fs.existsSync(archivo)) {
    archivo = path.join(raiz, 'index.html');
  }

  const extension = path.extname(archivo);
  res.writeHead(200, { 'Content-Type': tipos[extension] || 'application/octet-stream' });
  fs.createReadStream(archivo).pipe(res);
});

servidor.listen(8080, () => {
  console.log('App Flutter web en http://localhost:8080');
});
