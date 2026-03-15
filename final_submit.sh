#!/bin/bash
# Final submission script - run after completing App Privacy questionnaire
# This adds the version to the review submission and submits it

python3 << 'EOF'
import jwt, time, json, urllib.request, urllib.error

KEY_ID = "A7X78RHFU7"
ISSUER_ID = "b2c45e8e-67ca-43b8-a08c-f3c8efd78f68"
KEY_FILE = "/Users/dr.alexmitre/Downloads/AuthKey_A7X78RHFU7.p8"
APP_ID = "6760271451"
VERSION_ID = "a24be98a-09b1-4fe5-95d6-218c050d4de7"
SUBMISSION_ID = "939e558f-4930-49bd-a92b-c22d041b087d"

with open(KEY_FILE) as f:
    pk = f.read()

def token():
    return jwt.encode(
        {"iss": ISSUER_ID, "iat": int(time.time()), "exp": int(time.time())+1200, "aud": "appstoreconnect-v1"},
        pk, algorithm="ES256", headers={"kid": KEY_ID}
    )

def req(method, path, body=None):
    r = urllib.request.Request(f"https://api.appstoreconnect.apple.com{path}", 
                                data=json.dumps(body).encode() if body else None, method=method)
    r.add_header("Authorization", f"Bearer {token()}")
    r.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(r) as resp: return resp.status, json.loads(resp.read())
    except urllib.error.HTTPError as e: return e.code, json.loads(e.read())

# Step 1: Add version to review submission
print("Adding version to review submission...")
s, r = req("POST", "/v1/reviewSubmissionItems", {
    "data": {
        "type": "reviewSubmissionItems",
        "relationships": {
            "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": SUBMISSION_ID}},
            "appStoreVersion": {"data": {"type": "appStoreVersions", "id": VERSION_ID}}
        }
    }
})
print(f"Add item status: {s}")
if s not in [200, 201]:
    print(json.dumps(r, indent=2))
    print("\nERROR: Still needs App Privacy questionnaire?")
    exit(1)

ITEM_ID = r["data"]["id"]
print(f"Item ID: {ITEM_ID}")

# Step 2: Submit the review
print("\nSubmitting for review...")
s, r = req("PATCH", f"/v1/reviewSubmissions/{SUBMISSION_ID}", {
    "data": {
        "type": "reviewSubmissions",
        "id": SUBMISSION_ID,
        "attributes": {"submitted": True}
    }
})
print(f"Submit status: {s}")
print(json.dumps(r, indent=2)[:2000])

if s in [200, 201]:
    print("\n=== SUCCESS: YogaFire submitted for App Store review! ===")
else:
    print("\nERROR: Submission failed")
EOF
