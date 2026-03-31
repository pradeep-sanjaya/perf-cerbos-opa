package authz

# Input shape expected by k6-opa/test.js:
#
# input: {
#   user: {
#     id: "doctor-123",
#     role: "doctor",
#     department: "cardiology",
#     hospital_id: "H1"
#   },
#   resource: {
#     type: "patient",
#     id: "patient-456",
#     department: "cardiology",
#     hospital_id: "H1",
#     assigned_doctors: ["doctor-123"]
#   },
#   action: "view",
#   context: { ... }
# }

# allow is true when the user is a doctor, same hospital, and either
# assigned to the patient or in the same department. This mirrors
# the Cerbos patient policy.

default allow = false

allow if {
  input.action == "view"
  input.resource.type == "patient"
  input.user.role == "doctor"

  # Same hospital
  input.user.hospital_id == input.resource.hospital_id

  # Relationship OR department
  rel_or_dept
}

# rel_or_dept is true if either user_assigned_to_patient() or same_department()
rel_or_dept if {
  user_assigned_to_patient
}

rel_or_dept if {
  same_department
}

user_assigned_to_patient if {
  some i
  input.resource.assigned_doctors[i] == input.user.id
}

same_department if {
  input.user.department == input.resource.department
}
