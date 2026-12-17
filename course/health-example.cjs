const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');
const app = require('../index.js');

test('GET /health reports a healthy service', async (t) => {
  const server = app.listen(0, '127.0.0.1');
  t.after(() => server.close());
  await once(server, 'listening');
  const response = await fetch('http://127.0.0.1:' + server.address().port + '/health');
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { status: 'healthy' });
});
