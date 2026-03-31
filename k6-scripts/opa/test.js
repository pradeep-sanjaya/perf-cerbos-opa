import http from 'k6/http';
import { check } from 'k6';

export let options = {
  vus: 50,
  duration: '30s',
};

const payload = JSON.stringify({
  input: {
    user: {
      id: "doctor-123",
      role: "doctor",
      department: "cardiology",
      hospital_id: "H1"
    },
    resource: {
      type: "patient",
      id: "patient-456",
      department: "cardiology",
      hospital_id: "H1",
      assigned_doctors: ["doctor-123"]
    },
    action: "view",
    context: {
      shift: "active",
      emergency: false
    }
  }
});

export default function () {
  const res = http.post(
    'http://opa:8181/v1/data/authz/allow',
    payload,
    { headers: { 'Content-Type': 'application/json' } }
  );

  check(res, {
    'status is 200': (r) => r.status === 200,
  });
}

