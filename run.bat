@echo off
echo Setting up Python dependencies...
pip install -r requirements.txt

echo Setting up Flutter dependencies...
cd app
flutter pub get
cd ..

echo Starting the server in the background...
start /B python summary_server.py

echo Waiting for server to start (5 seconds)...
timeout /t 5 /nobreak

echo Running the Flutter client...
cd app
flutter run
cd ..

echo Setup and run complete.
pause
