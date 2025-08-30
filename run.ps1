Write-Host "Setting up Python dependencies..."
pip install -r requirements.txt

Write-Host "Setting up Flutter dependencies..."
Set-Location app
flutter pub get
Set-Location ..

Write-Host "Starting the server in the background..."
Start-Process python -ArgumentList "summary_server.py" -NoNewWindow

Write-Host "Waiting for server to start (5 seconds)..."
Start-Sleep -Seconds 5

Write-Host "Running the Flutter client..."
Set-Location app
flutter run
Set-Location ..

Write-Host "Setup and run complete."
