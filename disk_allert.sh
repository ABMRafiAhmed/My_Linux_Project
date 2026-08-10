#!/usr/bin/env bash
set -euo pipefail
THRESHOLD=80
CURRNT_USAGE=$(DF / | awk 'NR==2 {print $5}' | tr d '%')
echo "Current root partition usage: ${CURRENT_USAGE}%"
if [ "$CURRENT_USAGE" -gt "$THRESHOLD" ];
then
echo "Warning: Disk usage hase exceeded the threshold of ${THRESHOLD}%!"
else
cat << 'EOF' > disk_allert.sh
#!/usr/bin/env bash
set -euo pipefail
THRESHOLD=80
CURRNT_USAGE=$(DF / | awk 'NR==2 {print $5}' | tr d '%')
echo "Current root partition usage: ${CURRENT_USAGE}%"
if [ "$CURRENT_USAGE" -gt "$THRESHOLD" ];
then
echo "Warning: Disk usage hase exceeded the threshold of ${THRESHOLD}%!"
else
 echo "Status: Disk usage is within safe operating limits."
fi
