# Cerbos vs OPA Performance Evaluation

This project is a minimal setup to compare the performance of [Cerbos](https://cerbos.dev) and [Open Policy Agent (OPA)](https://www.openpolicyagent.org/) using [k6](https://k6.io/) load tests.

The comparison is done by running equivalent authorization checks against Cerbos and OPA under the same load profile.

## Project Overview

- **`docker-compose.yml`**
  - Defines services for:
    - **`cerbos`**: Cerbos PDP server, exposing port `3592`.
    - **`opa`**: OPA server, exposing port `8181`.
    - **`k6-cerbos`**: k6 container that runs the Cerbos load test script.
    - **`k6-opa`**: k6 container that runs the OPA load test script.
  - Sets up volumes so that:
    - Cerbos reads policies from `./policies/cerbos`.
    - OPA reads policies from `./policies/opa`.
    - k6 scripts are loaded from `./k6-scripts`.

- **`k6-scripts/`**
  - **`cerbos/test.js`**
    - k6 script that sends authorization requests to Cerbos at `http://cerbos:3592/api/check/resources`.
    - Uses a load profile defined via k6 `options` (e.g. number of VUs, duration).
  - **`opa/test.js`**
    - k6 script that sends data queries to OPA at `http://opa:8181/v1/data/authz/allow`.
    - Uses the same logical input as the Cerbos test (user, resource, action, context) to keep the comparison fair.

- **`policies/`**
  - **`policies/cerbos/`**
    - Expected to contain Cerbos policies (YAML) used by the Cerbos server.
  - **`policies/opa/`**
    - Expected to contain OPA policies (Rego) used by the OPA server.

You can add your own policies to these directories to model your authorization logic and measure performance under realistic conditions.

## Prerequisites

- Docker and Docker Compose installed.
- Policies present in:
  - `policies/cerbos` for Cerbos.
  - `policies/opa` for OPA.

> Note: On newer Docker installations, you can use `docker compose` instead of `docker-compose` in the commands below.

## How to Run

### 1. Start Cerbos and OPA services

From the project root:

```bash
docker-compose up cerbos opa
# or:
# docker compose up cerbos opa
```

This starts:

- `cerbos` on port `3592`.
- `opa` on port `8181`.

Leave this terminal running while you execute the tests.

### 2. Run Cerbos performance test

In a new terminal (also from the project root):

```bash
docker-compose run --rm k6-cerbos
# or:
# docker compose run --rm k6-cerbos
```

This command:

- Starts a temporary `k6-cerbos` container.
- Mounts `k6-scripts/cerbos/test.js` into the container.
- Runs the k6 script against the Cerbos API at `http://cerbos:3592/api/check/resources`.
- Removes the container after the test completes (`--rm`).

#### Manually calling Cerbos with curl

You can also send a single test request to Cerbos using `curl` (useful for debugging):

```bash
curl -v http://localhost:3592/api/check/resources \
  -H "Content-Type: application/json" \
  -d '{
    "requestId": "manual-test",
    "includeMeta": false,
    "principal": {
      "id": "doctor-123",
      "roles": ["doctor"],
      "attr": {
        "department": "cardiology",
        "hospital_id": "H1"
      }
    },
    "resources": [
      {
        "resource": {
          "kind": "patient",
          "id": "patient-456",
          "attr": {
            "department": "cardiology",
            "hospital_id": "H1",
            "assigned_doctors": ["doctor-123"]
          }
        },
        "actions": ["view"]
      }
    ]
  }'
```

This payload matches the policy used by the Cerbos k6 test.

### 3. Run OPA performance test

Similarly, to run the OPA test:

```bash
docker-compose run --rm k6-opa
# or:
# docker compose run --rm k6-opa
```

This command:

- Starts a temporary `k6-opa` container.
- Mounts `k6-scripts/opa/test.js` into the container.
- Runs the k6 script against the OPA API at `http://opa:8181/v1/data/authz/allow`.
- Removes the container after the test completes (`--rm`).

### 4. Alternative: One-shot runs with Docker Compose

You can also let Docker Compose start the PDP and k6 together in one shot:

```bash
docker-compose up k6-cerbos
# or:
docker-compose up k6-opa
```

In this mode:

- `k6-cerbos` will start Cerbos automatically via `depends_on` and then run the Cerbos k6 test.
- `k6-opa` will start OPA automatically via `depends_on` and then run the OPA k6 test.

The corresponding k6 container will exit when the test finishes; the Cerbos/OPA containers may continue running.
