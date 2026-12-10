import { spawn } from 'node:child_process';
import { test } from 'node:test';
import assert from 'node:assert/strict';

test('la página responde correctamente por HTTP', async () => {
  const server = spawn('npm', ['run', 'dev', '--', '--port', '4173', '--strictPort'], { shell: process.platform === 'win32', stdio: 'ignore' });
  try {
    let response;
    for (let attempt = 0; attempt < 40; attempt++) {
      try { response = await fetch('http://127.0.0.1:4173/'); break; }
      catch { await new Promise(resolve => setTimeout(resolve, 250)); }
    }
    assert.ok(response, 'Vite debe iniciar');
    assert.equal(response.status, 200);
    assert.match(await response.text(), /<title>React \+ OCI<\/title>/);
  } finally { server.kill(); }
});
