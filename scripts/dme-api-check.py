#!/usr/bin/env python3
"""Read-only DNS Made Easy API check (signed GET).

Decrypts the DME API credentials from settings/secrets.yaml in-process and
performs a signed request. Prints only the HTTP status; never prints secrets.
Exit code 0 = API reachable with the stored keys, 1 = not.
"""
import subprocess, sys, hmac, hashlib, json, urllib.request, email.utils, yaml

try:
    src = subprocess.run(['sops', '-d', 'settings/secrets.yaml'],
                         capture_output=True, text=True, check=True).stdout
    creds = yaml.safe_load(src)['dnsmadeeasy']['credentials']
    ak, sk = creds['api_key'], creds['secret_key']
except Exception as e:
    sys.exit(f"could not read credentials: {e}")

req_date = email.utils.formatdate(usegmt=True)
hmac_hex = hmac.new(sk.encode(), req_date.encode(), hashlib.sha1).hexdigest()
req = urllib.request.Request(
    "https://api.dnsmadeeasy.com/V2.0/dns/managed/",
    headers={'x-dnsme-apiKey': ak, 'x-dnsme-requestDate': req_date,
             'x-dnsme-hmac': hmac_hex, 'Accept': 'application/json'})
try:
    with urllib.request.urlopen(req, timeout=20) as r:
        body = json.loads(r.read().decode())
        print(f"API OK ({r.status}) — {len(body.get('data', []))} domains")
except Exception as e:
    print(f"API FAILED — {e}")
    sys.exit(1)
