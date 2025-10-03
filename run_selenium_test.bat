@echo off
echo Installing Selenium requirements...
pip install -r requirements_selenium.txt

echo.
echo Starting ChillChain Frontend Test Suite...
echo Make sure your Flutter app is running on http://localhost:3000
echo Make sure your backend is running on http://localhost:5000
echo.
pause

python selenium_full_test.py

echo.
echo Test completed!
pause
