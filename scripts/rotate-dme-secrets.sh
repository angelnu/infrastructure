#!/usr/bin/env bash
# Rotate DNS Made Easy credentials used by this repository.
# See docs/plans/dme-credential-rotation.md for context.
# Re-encrypts the SOPS files in place; never writes plaintext to disk except a
# short-lived temp file under /tmp/opencode that is removed afterwards.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .sops.yaml ] || { echo "run from the repository (no .sops.yaml found)"; exit 1; }

prompt_secret() { local v; read -r -s -p "$1" v; printf '\n' >&2; printf '%s' "$v"; }

NEW_API_KEY="$(prompt_secret 'New DME API key:    ')"
NEW_API_SECRET="$(prompt_secret 'New DME API secret: ')"
NEW_DDNS_PW="$(prompt_secret 'New DDNS password (applies to the 4 records + VyOS): ')"

[ -n "$NEW_API_KEY" ]    || { echo "API key is empty"    >&2; exit 1; }
[ -n "$NEW_API_SECRET" ] || { echo "API secret is empty" >&2; exit 1; }
[ -n "$NEW_DDNS_PW" ]    || { echo "DDNS password is empty" >&2; exit 1; }

echo ">> settings/secrets.yaml (API credentials)"
sops set settings/secrets.yaml '["dnsmadeeasy"]["credentials"]["api_key"]'    "\"$NEW_API_KEY\""
sops set settings/secrets.yaml '["dnsmadeeasy"]["credentials"]["secret_key"]' "\"$NEW_API_SECRET\""

echo ">> settings/vyos.yaml (VyOS DDNS client)"
sops set settings/vyos.yaml '["common"]["dynamic_dns"]["password"]' "\"$NEW_DDNS_PW\""

echo ">> settings/domains.yaml (4 dynamic records under angelnu.com)"
mkdir -p /tmp/opencode
python3 - "$NEW_DDNS_PW" <<'PY'
import subprocess, sys, os, tempfile, yaml

pw = sys.argv[1]
target = 'settings/domains.yaml'
names = {'casa96-dyndns', 'reinsburg128', 'madrid', 'pueblo'}

plain = subprocess.run(['sops', '-d', target], capture_output=True, text=True, check=True).stdout
data = yaml.safe_load(plain)

n = 0
for dom in data.get('domains', []):
    if dom.get('url') != 'angelnu.com':
        continue
    for rec in dom.get('records', []):
        if isinstance(rec, dict) and rec.get('dynamic_dns') and rec.get('name') in names:
            rec['password'] = int(pw) if pw.isdigit() else pw
            n += 1
if n != 4:
    sys.exit(f'expected 4 dynamic records, matched {n} — aborting, no change written')

fd, tmp = tempfile.mkstemp(dir='/tmp/opencode', suffix='.yaml')
os.close(fd)
with open(tmp, 'w') as fh:
    yaml.safe_dump(data, fh, sort_keys=False, default_flow_style=False)

enc = subprocess.run(
    ['sops', '-e', '--config', '.sops.yaml', '--input-type', 'yaml', '--output-type', 'yaml', tmp],
    capture_output=True, text=True, check=True).stdout

with open(target + '.new', 'w') as fh:
    fh.write(enc)
os.replace(target + '.new', target)   # atomic swap only after success
os.remove(tmp)
print(f'   updated {n} records')
PY

echo
echo "Done. Review the diff, then: terraform init && terraform plan && terraform apply"
echo "Remember: commit only after you have reviewed the changes."
