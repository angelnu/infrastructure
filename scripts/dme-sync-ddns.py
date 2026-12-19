#!/usr/bin/env python3
"""Sync the *current* DNS Made Easy per-record dynamic-DNS passwords into the
SOPS config. Use after DME has (re)generated the dynamic record secrets (e.g.
the 2026-11 incident, which invalidated the previous ones).

Idempotent: if nothing differs, it writes nothing. Use --dry-run to only report.

Targets
  settings/domains.yaml -> angelnu.com dynamic records (casa96-dyndns,
                           reinsburg128, madrid, pueblo)
  settings/vyos.yaml    -> common.dynamic_dns.password, i.e. the record the
                           router updates (casa96-ha, id 206684977)

Secrets are handled via sops only; values are never printed.
"""
import subprocess, sys, yaml, hmac, hashlib, json, urllib.request, email.utils, os, tempfile

DOMAIN = 'angelnu.com'
ROUTER_RECORD = 'casa96-ha'            # must match settings/vyos.yaml host-name (206684977)
DRY = '--dry-run' in sys.argv


def sh(*a, **k):
    return subprocess.run(a, capture_output=True, text=True, check=True, **k)


def decrypt(path):
    return yaml.safe_load(sh('sops', '-d', path).stdout)


def reencrypt(path, data):
    fd, tmp = tempfile.mkstemp(dir='/tmp/opencode', suffix='.yaml')
    os.close(fd)
    with open(tmp, 'w') as fh:
        yaml.safe_dump(data, fh, sort_keys=False, default_flow_style=False)
    enc = sh('sops', '-e', '--config', '.sops.yaml', '--input-type', 'yaml',
             '--output-type', 'yaml', tmp).stdout
    if not DRY:
        with open(path + '.new', 'w') as fh:
            fh.write(enc)
        os.replace(path + '.new', path)
    os.remove(tmp)


def api(path, creds):
    rd = email.utils.formatdate(usegmt=True)
    hm = hmac.new(creds['secret_key'].encode(), rd.encode(), hashlib.sha1).hexdigest()
    req = urllib.request.Request("https://api.dnsmadeeasy.com/V2.0" + path, headers={
        'x-dnsme-apiKey': creds['api_key'], 'x-dnsme-requestDate': rd,
        'x-dnsme-hmac': hm, 'Accept': 'application/json'})
    with urllib.request.urlopen(req, timeout=20) as r:
        return json.loads(r.read().decode())


def main():
    creds = decrypt('settings/secrets.yaml')['dnsmadeeasy']['credentials']
    dom = next(d for d in api('/dns/managed/', creds)['data'] if d['name'] == DOMAIN)
    recs = {r['name']: r for r in api(f"/dns/managed/{dom['id']}/records", creds)['data']
            if r.get('dynamicDns')}

    changed = []

    # 1) domains.yaml
    domains = decrypt('settings/domains.yaml')
    n = 0
    for d in domains['domains']:
        if d.get('url') != DOMAIN:
            continue
        for r in d['records']:
            if isinstance(r, dict) and r.get('dynamic_dns') and r['name'] in recs:
                if str(r.get('password')) != str(recs[r['name']]['password']):
                    r['password'] = recs[r['name']]['password']
                    changed.append('domains.yaml:' + r['name'])
                n += 1
    if n != 4:
        sys.exit(f"expected 4 dynamic records in domains.yaml, found {n} — aborting")
    if any(c.startswith('domains.yaml') for c in changed):
        reencrypt('settings/domains.yaml', domains)

    # 2) vyos.yaml
    vyos = decrypt('settings/vyos.yaml')
    if ROUTER_RECORD not in recs:
        sys.exit(f"record {ROUTER_RECORD} not found in DME — aborting")
    newpw = recs[ROUTER_RECORD]['password']
    if str(vyos['common']['dynamic_dns'].get('password')) != str(newpw):
        vyos['common']['dynamic_dns']['password'] = newpw
        changed.append('vyos.yaml:' + ROUTER_RECORD)
        reencrypt('settings/vyos.yaml', vyos)

    if changed:
        print(("would update " if DRY else "updated ") + ", ".join(changed))
    else:
        print("already in sync — nothing to do")


if __name__ == '__main__':
    main()
