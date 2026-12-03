#!/usr/bin/env bash
set -e  # Stop immediately if any command fails

echo "1/3 Installing dependencies..."
pip install -r requirements.txt
pip install -r frontend/requirements.txt

echo "2/3 Setting up database (skips if already built)..."
python db_setup.py

echo "3/3 Starting Baseball Attendance Dashboard..."
cd frontend/src
python app.py