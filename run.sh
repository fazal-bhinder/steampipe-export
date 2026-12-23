sudo chmod 777 /usr/local/bin
make build plugin=chaos plugin_version=v2.0.3 plugin_github_url=github.com/turbot/steampipe-plugin-chaos > /tmp/b.log 2>&1 || { tail -30 /tmp/b.log; exit 1; }
gofmt -l main.go; go version -m /usr/local/bin/steampipe_export_chaos | grep plugin-sdk
if false; then
python3 - <<'P' > /tmp/steps.sh
import re
s=open('.github/workflows/test.yml').read()
print("set -e"); 
for b in s.split('      - name: Check a')[1:]:
    print("\n".join(l[10:] for l in b.split('run: |\n')[1].splitlines()))
P
cat /tmp/steps.sh; bash -e /tmp/steps.sh; echo STEPS OK; else
export STEAMPIPE_LOG_LEVEL=OFF
for t in; do
  for i in $(seq 25); do rc=0; timeout 60 steampipe_export_chaos $t --limit 200 > /tmp/o.$t 2>/tmp/e.$t || rc=$?; echo "$t exit $rc"; done | sort | uniq -c
  echo "   stdout $(wc -l < /tmp/o.$t) lines; stderr: $(tail -c 250 /tmp/e.$t | tr '\n' '|')"
done
(cd work; go test . 2>&1 | tail -5; go vet . || true); fi
