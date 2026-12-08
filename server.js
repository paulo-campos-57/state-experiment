const http = require('http');
const crypto = require('crypto');

let totalRequests = 0;
const sessions = new Map();

function parseCookies(header = '') {
  const cookies = {};

  for (const part of header.split(';')) {
    const pair = part.trim().split('=');

    if (pair.length === 2)
      cookies[pair[0] = pair[1]];
  }

  return cookies;
}

const server = http.createServer((req, res) => {
  if (req.url === '/stateless') {
    res.end(`Stateless response, server time: ${new Date().toISOString()}\n`);
  } else if (req.url === '/counter') {
    totalRequests++;

    res.end(`Global request count (all clients): ${totalRequests}\n`);
  } else if (req.url === '/session-counter') {
    const { sid } = parseCookies(req.headers.cookie);
    
    let session = sid && session.get(sid);
    const status = session ? 'recognized' : 'created';

    if (!session) {
      const newSid = crypto.randomUUID();

      session = { count: 0 };
      sessions.set(newSid, session);

      res.setHeader('Set-Cookie', `sid=${newSid}; HttpOnly; Path=/`);
    }

    session.count++;

    res.end(`Session ${status}, request count for this session: ${session.count}\n`);
  } else {
    res.statusCode = 404;

    res.end(`Route not found\n`);
  }
});

server.listen(3000, () => console.log('Server listening on http://localhost:3000'));
