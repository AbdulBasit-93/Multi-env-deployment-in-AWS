#!/usr/bin/env bash
# Runs on the target VM via its self-hosted agent (runner).
# First run bootstraps the VM; every run deploys. Environment name comes from the pipeline.
set -euo pipefail
APP_DIR=/opt/cicd-app
APP_ENV="${APP_ENV:-UNKNOWN}"

# ---- one-time bootstrap (only does work the first time) ----
if [ ! -d "$APP_DIR/.venv" ]; then
  echo ">> First run on this VM - bootstrapping..."
  sudo apt-get update -y
  sudo apt-get install -y python3-venv python3-pip rsync
  sudo mkdir -p "$APP_DIR"
  sudo chown -R "$USER":"$USER" "$APP_DIR"
  python3 -m venv "$APP_DIR/.venv"
fi

# environment name for THIS vm (set by the pipeline)
echo "APP_ENV=$APP_ENV" | sudo tee /etc/cicd-app.env >/dev/null

if [ ! -f /etc/systemd/system/cicd-app.service ]; then
  sudo tee /etc/systemd/system/cicd-app.service >/dev/null <<'UNIT'
[Unit]
Description=CICD Demo App
After=network.target
[Service]
WorkingDirectory=/opt/cicd-app
EnvironmentFile=/etc/cicd-app.env
ExecStart=/opt/cicd-app/.venv/bin/gunicorn -b 0.0.0.0:8000 app:app
Restart=always
User=ubuntu
[Install]
WantedBy=multi-user.target
UNIT
  sudo systemctl daemon-reload
  sudo systemctl enable cicd-app
fi

# ---- deploy (every run) ----
sudo rsync -a --delete --exclude '.git' --exclude '.venv' ./ "$APP_DIR"/
"$APP_DIR/.venv/bin/pip" install -q -r "$APP_DIR/requirements.txt"
sudo systemctl restart cicd-app
sleep 2
echo "Deployed to $APP_ENV. Health check:"
curl -s http://localhost:8000/health && echo
