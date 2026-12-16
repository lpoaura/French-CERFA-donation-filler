#!/bin/bash
# Setup script for cerfaFiller Dev Container
# This script is run automatically when the container starts

set -e

echo "Starting cerfaFiller development environment setup..."

# Activate the virtual environment
if [ -f "/app/.venv/bin/activate" ]; then
    source /app/.venv/bin/activate
    echo "Virtual environment activated"
else
    echo "Creating virtual environment..."
    python -m venv /app/.venv
    source /app/.venv/bin/activate
    pip install --no-cache-dir -r /app/requirements.txt
    pip install debugpy ruff pre-commit
fi

# Navigate to app directory
cd /app

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL..."
for i in {1..30}; do
    if pg_isready -h db -U dbuser -d cerfafiller_dev 2>/dev/null; then
        echo "PostgreSQL is ready!"
        break
    fi
    sleep 2
    echo "Waiting for PostgreSQL ($i/30)..."
done

# Run migrations
echo "Running migrations..."
python manage.py migrate --noinput

# Collect static files
echo "Collecting static files..."
python manage.py collectstatic --noinput

# Install pre-commit hooks
echo "Installing pre-commit hooks..."
pre-commit install

echo ""
echo "=========================================="
echo "cerfaFiller Dev Container is ready!"
echo "=========================================="
echo ""
echo "To start the development server:"
echo "  python manage.py runserver 0.0.0.0:8000"
echo ""
echo "To run with the debugger (port 5678):"
echo "  python -m debugpy --listen 0.0.0.0:5678 --wait-for-client manage.py runserver 0.0.0.0:8000"
echo ""
echo "To access the database:"
echo "  psql -h db -U dbuser -d cerfafiller_dev"
echo ""
