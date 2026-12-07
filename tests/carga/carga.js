import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE = __ENV.BASE_URL || 'http://localhost:8081';
const CAMPANA_ID = __ENV.CAMPANA_ID || '1';

export const options = {
  stages: [
    { duration: '30s', target: Number(__ENV.VUS || 10) },
    { duration: '60s', target: Number(__ENV.VUS || 10) },
    { duration: '30s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.02'],
    http_req_duration: ['p(95)<3000'],
  },
};

export function setup() {
  const res = http.post(BASE + '/api/auth/login',
    JSON.stringify({ email: __ENV.K6_USER, password: __ENV.K6_PASS }),
    { headers: { 'Content-Type': 'application/json' } });
  check(res, { 'login 200': r => r.status === 200 });
  return { token: res.json('token') };
}

export default function (data) {
  const params = { headers: { Authorization: 'Bearer ' + data.token } };
  const lista = http.get(BASE + '/api/procesos?campanaId=' + CAMPANA_ID, params);
  check(lista, { 'procesos 200': r => r.status === 200 });
  sleep(1);
}
