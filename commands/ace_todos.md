Run this bash script and show me the output grouped by type. Do not interpret — just display.

```bash
echo "=== TODOs & FIXMEs ==="
echo ""
for tag in TODO FIXME HACK XXX; do
  RESULTS=$(grep -rn "$tag" --include='*.py' --include='*.ts' --include='*.js' \
    --include='*.rs' --include='*.go' --include='*.java' . 2>/dev/null | \
    grep -v node_modules | grep -v __pycache__ | grep -v '.git/' | grep -v 'dist/')
  COUNT=$(echo "$RESULTS" | grep -c . 2>/dev/null || echo "0")
  if [ "$COUNT" -gt 0 ]; then
    echo "--- $tag ($COUNT) ---"
    echo "$RESULTS" | head -15
    [ "$COUNT" -gt 15 ] && echo "  ... and $((COUNT - 15)) more"
    echo ""
  fi
done
echo "=== DONE ==="
```
