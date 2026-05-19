#!/bin/bash

# =========================================================
# VMSS BOOTSTRAP SCRIPT
# Organic Ghee App + MongoDB + PM2 + Nginx
# Ubuntu 22.04 / 24.04
# =========================================================

set -e

# =========================================================
# LOGGING
# =========================================================

exec > >(tee -a /var/log/bootstrap.log) 2>&1

echo "========================================="
echo "VMSS Bootstrap Started"
echo "Date: $(date)"
echo "========================================="

# =========================================================
# CONFIGURATION (injected by Terraform templatefile)
# =========================================================

APP_USER="${admin_username}"
APP_HOME="/home/$APP_USER"
APP_NAME="organic-ghee"
APP_DIR="$APP_HOME/Organic_Ghee"
GITHUB_REPO="${github_repo}"
APP_PORT="${app_port}"
MONGO_DB_NAME="${mongo_db_name}"

# =========================================================
# SYSTEM UPDATE
# =========================================================

echo "[1/10] Updating system..."

apt-get update -y

DEBIAN_FRONTEND=noninteractive apt-get upgrade -y

# =========================================================
# INSTALL DEPENDENCIES
# =========================================================

echo "[2/10] Installing dependencies..."

apt-get install -y \
    curl \
    wget \
    git \
    gnupg \
    ca-certificates \
    lsb-release \
    apt-transport-https \
    software-properties-common \
    netcat-openbsd \
    build-essential \
    nginx

# =========================================================
# INSTALL MONGODB
# =========================================================

echo "[3/10] Installing MongoDB..."

rm -f /usr/share/keyrings/mongodb-server-7.0.gpg

curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg

echo "deb [ arch=amd64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | \
tee /etc/apt/sources.list.d/mongodb-org-7.0.list

apt-get update -y

apt-get install -y mongodb-org

# =========================================================
# CONFIGURE MONGODB
# =========================================================

echo "[4/10] Configuring MongoDB..."

cp /etc/mongod.conf /etc/mongod.conf.backup

cat > /etc/mongod.conf << MONGOEOF
storage:
  dbPath: /var/lib/mongodb

systemLog:
  destination: file
  logAppend: true
  path: /var/log/mongodb/mongod.log

net:
  port: 27017
  bindIp: 127.0.0.1

processManagement:
  timeZoneInfo: /usr/share/zoneinfo
MONGOEOF

systemctl daemon-reload
systemctl enable mongod
systemctl restart mongod

sleep 5

systemctl status mongod --no-pager

echo "MongoDB configured successfully"

# =========================================================
# INSTALL NODE.JS
# =========================================================

echo "[5/10] Installing Node.js..."

curl -fsSL https://deb.nodesource.com/setup_20.x | bash -

apt-get install -y nodejs

echo "Node Version: $(node -v)"
echo "NPM Version : $(npm -v)"

# =========================================================
# INSTALL PM2
# =========================================================

echo "[6/10] Installing PM2..."

npm install -g pm2

pm2 -v

# =========================================================
# CLONE APPLICATION
# =========================================================

echo "[7/10] Cloning application..."

mkdir -p $APP_HOME

chown -R $APP_USER:$APP_USER $APP_HOME

if [ -d "$APP_DIR" ]; then
    rm -rf $APP_DIR
fi

sudo -u $APP_USER git clone $GITHUB_REPO $APP_DIR

echo "Repository cloned successfully"

# =========================================================
# INSTALL APPLICATION DEPENDENCIES
# =========================================================

echo "[8/10] Installing npm dependencies..."

cd $APP_DIR

chown -R $APP_USER:$APP_USER $APP_DIR

sudo -u $APP_USER npm install

if [ -d "$APP_DIR/server" ]; then
    cd $APP_DIR/server
    sudo -u $APP_USER npm install
    cd $APP_DIR
fi

echo "npm dependencies installed"

# =========================================================
# CREATE ENV FILE
# =========================================================

echo "[9/10] Creating .env file..."

cat > $APP_DIR/.env << ENVEOF
PORT=$APP_PORT
NODE_ENV=production
MONGODB_URI=mongodb://127.0.0.1:27017/$MONGO_DB_NAME
ENVEOF

chown $APP_USER:$APP_USER $APP_DIR/.env

echo ".env file created"

# =========================================================
# FIX NODEMON ISSUE
# =========================================================

echo "Fixing package.json start script..."

sed -i 's/nodemon/node/g' $APP_DIR/package.json || true

# =========================================================
# START APPLICATION
# =========================================================

echo "[10/10] Starting application..."

cd $APP_DIR

sudo -u $APP_USER pm2 delete all || true

sudo -u $APP_USER pm2 start src/app.js \
  --name "$APP_NAME"

sudo -u $APP_USER pm2 save

env PATH=$PATH:/usr/bin pm2 startup systemd \
    -u $APP_USER \
    --hp $APP_HOME

systemctl enable pm2-$APP_USER || true

# =========================================================
# CONFIGURE NGINX
# =========================================================

echo "Configuring Nginx reverse proxy..."

cat > /etc/nginx/sites-available/default << NGINXEOF
server {

    listen 80;

    server_name _;

    location / {

        proxy_pass http://127.0.0.1:$APP_PORT;

        proxy_http_version 1.1;

        proxy_set_header Upgrade \$http_upgrade;

        proxy_set_header Connection 'upgrade';

        proxy_set_header Host \$host;

        proxy_cache_bypass \$http_upgrade;
    }
}
NGINXEOF

nginx -t

systemctl restart nginx

systemctl enable nginx

# =========================================================
# HEALTH CHECK
# =========================================================

echo "Performing health check..."

sleep 15

echo "Testing Node app..."

curl http://127.0.0.1:$APP_PORT || true

echo "Testing Nginx..."

curl http://127.0.0.1 || true

# =========================================================
# FINAL STATUS
# =========================================================

PRIVATE_IP=$(hostname -I | awk '{print $1}')

echo ""
echo "========================================="
echo "BOOTSTRAP COMPLETED SUCCESSFULLY"
echo "========================================="
echo "App Name      : $APP_NAME"
echo "App Port      : $APP_PORT"
echo "App Directory : $APP_DIR"
echo "Private IP    : $PRIVATE_IP"
echo ""
echo "Useful Commands:"
echo "pm2 status"
echo "pm2 logs $APP_NAME"
echo "systemctl status mongod"
echo "systemctl status nginx"
echo "cat /var/log/bootstrap.log"
echo "========================================="