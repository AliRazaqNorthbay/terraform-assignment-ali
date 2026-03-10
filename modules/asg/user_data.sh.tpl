#!/bin/bash
exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

if [ -f /root/user-data-complete ]; then
  echo "User data already executed, exiting."
  exit 0
fi

yum update -y

# Install Apache, PHP, MySQL client, Redis client, jq, awscli
yum install -y httpd php php-mysqlnd php-cli php-pdo php-json php-redis mysql jq awscli redis

systemctl enable httpd
systemctl start httpd

mkdir -p /var/www/html

STATIC_BUCKET="${STATIC_BUCKET}"
APP_PREFIX="${APP_PREFIX}"
DB_SECRET_ARN="${DB_SECRET_ARN}"
AWS_REGION="${AWS_REGION}"
DB_HOST="${DB_HOST}"
DB_PORT="${DB_PORT}"

echo "Syncing application code from s3://${STATIC_BUCKET}/${APP_PREFIX}"
aws s3 sync "s3://${STATIC_BUCKET}/${APP_PREFIX}" /var/www/html || echo "S3 sync failed or no objects found."

echo "Fetching DB credentials from Secrets Manager"
SECRET_VALUE=$(aws secretsmanager get-secret-value --secret-id "${DB_SECRET_ARN}" --region "${AWS_REGION}" --query SecretString --output text 2>/dev/null || echo '{}')

DB_NAME=$(echo "$SECRET_VALUE" | jq -r '.dbname // "appdb"')
DB_USER=$(echo "$SECRET_VALUE" | jq -r '.username // "appuser"')
DB_PASS=$(echo "$SECRET_VALUE" | jq -r '.password // ""')

cat >/var/www/html/config.php <<CONFIG
<?php
define('DB_HOST', '$DB_HOST');
define('DB_PORT', '$DB_PORT');
define('DB_NAME', '$DB_NAME');
define('DB_USER', '$DB_USER');
define('DB_PASS', '$DB_PASS');
?>
CONFIG

cat >/var/www/html/health.php <<'HEALTH'
<?php
http_response_code(200);
echo "OK";
?>
HEALTH

chown -R apache:apache /var/www/html
systemctl restart httpd

touch /root/user-data-complete
echo "User data completed."

