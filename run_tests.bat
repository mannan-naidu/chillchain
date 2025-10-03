@echo off
echo ============================================================
echo CHILLCHAIN TEST RUNNER
echo ============================================================
echo.

echo Checking if Python is installed...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.8+ and try again
    pause
    exit /b 1
)

echo Python found. Installing requirements...
pip install -r requirements.txt

echo.
echo ============================================================
echo CHOOSE TEST TYPE
echo ============================================================
echo 1. Test APIs only
echo 2. Test Web App only (Selenium)
echo 3. Test both APIs and Web App
echo 4. Exit
echo.

set /p choice="Enter your choice (1-4): "

if "%choice%"=="1" (
    echo.
    echo Running API tests...
    python test_apis.py
) else if "%choice%"=="2" (
    echo.
    echo Running Selenium web tests...
    python selenium_tests.py
) else if "%choice%"=="3" (
    echo.
    echo Running both API and web tests...
    python run_tests_simple.py
) else if "%choice%"=="4" (
    echo Exiting...
    exit /b 0
) else (
    echo Invalid choice. Please run the script again.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo TESTS COMPLETED
echo ============================================================
echo Check the results above for any failures.
echo.
pause
