import { spawn } from 'node:child_process';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:net';

test('la pagina responde correctamente por HTTP', async () => {
  const port = await new Promise((resolve, reject) => {
    const socket = createServer();
    socket.once('error', reject);
    socket.listen(0, '127.0.0.1', () => {
      const freePort = socket.address().port;
      socket.close(() => resolve(freePort));
    });
  });
  const server = spawn(process.execPath, ['node_modules/vite/bin/vite.js', '--host', '127.0.0.1', '--port', String(port), '--strictPort'], { stdio: 'ignore' });
  try {
    let response;
    for (let attempt = 0; attempt < 40; attempt++) {
      try { response = await fetch(`http://127.0.0.1:${port}/`); break; }
      catch { await new Promise(resolve => setTimeout(resolve, 250)); }
    }
    assert.ok(response, 'Vite debe iniciar');
    assert.equal(response.status, 200);
    assert.match(await response.text(), /<title>vite-default-react<\/title>/);
  } finally { server.kill(); }
});
