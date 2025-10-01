#!/bin/bash

echo "Setting up Python dependencies..."
pip install -r requirements.txt

echo "Setting up Flutter dependencies..."
cd app
flutter pub get
cd ..

echo "Starting the server in the background..."
python3 summary_server.py &
SERVER_PID=$!

echo "Waiting for server to start (5 seconds)..."
sleep 5

echo "Running the Flutter client..."
cd app
flutter run

echo "Killing the server process..."
kill $SERVER_PID

echo "Setup and run complete."
