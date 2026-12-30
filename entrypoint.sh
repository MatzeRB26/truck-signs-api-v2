#!/usr/bin/env bash
set -e

echo "Waiting for postgres to connect ..."

# Wait until the database accepts connections (sleep so we don't busy-loop)
while ! nc -z "$DB_HOST" "$DB_PORT"; do
  sleep 5
done

echo "PostgreSQL is active"

# manage.py lives in the src/ directory
cd src

# Apply database migrations before the app starts
python manage.py migrate
echo "Migrations finished"

# Collect static files (served by WhiteNoise)
python manage.py collectstatic --noinput

# Create the superuser only if it does not exist yet (idempotent)
python manage.py shell -c "
import os
from django.contrib.auth import get_user_model
User = get_user_model()
username = os.environ['DJANGO_SUPERUSER_USERNAME']
if not User.objects.filter(username=username).exists():
    User.objects.create_superuser(
        username,
        os.environ.get('DJANGO_SUPERUSER_EMAIL', ''),
        os.environ['DJANGO_SUPERUSER_PASSWORD'],
    )
    print('Superuser created')
else:
    print('Superuser already exists, skipping')
"

# Start the WSGI application (gunicorn) on port 8020
gunicorn tsa_app.wsgi:application --bind 0.0.0.0:8020 --workers 4
