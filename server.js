const http = require('http');
const os = require('os');

http.createServer((req, res) => {
  console.log(`${new Date().toISOString()} ${req.method} ${req.url}`);
  res.setHeader('Content-Type', 'application/json');
  res.end(JSON.stringify({ mensaje: 'Hola desde la version 4 -> jenkins automatizado ', pod: os.hostname() }));
}).listen(3000, () => console.log('API escuchando en el puerto 3000 -> jenkins'));