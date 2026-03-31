import http from 'k6/http';
import { check } from 'k6';

export let options = {
  vus: 50,
  duration: '30s',
};

const payload = JSON.stringify({
  requestId: 'k6-cerbos-test',
  includeMeta: false,
  principal: {
    id: 'doctor-123',
    roles: ['doctor'],
    attr: {
      department: 'cardiology',
      hospital_id: 'H1',
    },
  },
  resources: [
    {
      resource: {
        kind: 'patient',
        id: 'patient-456',
        attr: {
          department: 'cardiology',
          hospital_id: 'H1',
          assigned_doctors: ['doctor-123'],
        },
      },
      actions: ['view'],
    },
  ],
});

export default function () {
  const res = http.post(
    'http://cerbos:3592/api/check/resources',
    payload,
    { headers: { 'Content-Type': 'application/json' } }
  );

  check(res, {
    'status is 200': (r) => r.status === 200,
  });
}
