#!/usr/bin/env python3
"""
ChillChain Test Setup Script
Sets up the testing environment and installs dependencies
"""

import subprocess
import sys
import os

def install_python_packages():
    """Install required Python packages"""
    print("Installing Python packages...")
    packages = [
        "selenium==4.15.2",
        "requests==2.31.0",
        "webdriver-manager==4.0.1",
        "newman"
    ]
    
    for package in packages:
        try:
            print(f"Installing {package}...")
            subprocess.check_call([sys.executable, "-m", "pip", "install", package])
            print(f"✓ {package} installed successfully")
        except subprocess.CalledProcessError as e:
            print(f"✗ Failed to install {package}: {e}")

def install_chrome_driver():
    """Install ChromeDriver using webdriver-manager"""
    print("\nSetting up ChromeDriver...")
    try:
        from webdriver_manager.chrome import ChromeDriverManager
        from selenium import webdriver
        from selenium.webdriver.chrome.service import Service
        
        # This will automatically download and setup ChromeDriver
        driver_path = ChromeDriverManager().install()
        print(f"✓ ChromeDriver installed at: {driver_path}")
        
        # Test ChromeDriver
        options = webdriver.ChromeOptions()
        options.add_argument("--headless")
        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        
        service = Service(driver_path)
        driver = webdriver.Chrome(service=service, options=options)
        driver.get("https://www.google.com")
        driver.quit()
        print("✓ ChromeDriver test successful")
        
    except Exception as e:
        print(f"✗ ChromeDriver setup failed: {e}")
        print("Please install Chrome browser and try again")

def create_test_directories():
    """Create necessary directories for test outputs"""
    print("\nCreating test directories...")
    directories = ["test_results", "screenshots", "logs"]
    
    for directory in directories:
        try:
            os.makedirs(directory, exist_ok=True)
            print(f"✓ Created directory: {directory}")
        except Exception as e:
            print(f"✗ Failed to create {directory}: {e}")

def check_system_requirements():
    """Check system requirements"""
    print("\nChecking system requirements...")
    
    # Check Python version
    python_version = sys.version_info
    if python_version.major >= 3 and python_version.minor >= 8:
        print(f"✓ Python {python_version.major}.{python_version.minor} detected")
    else:
        print(f"✗ Python 3.8+ required, found {python_version.major}.{python_version.minor}")
        return False
    
    # Check if Chrome is installed
    try:
        import subprocess
        result = subprocess.run(["google-chrome", "--version"], capture_output=True, text=True)
        if result.returncode == 0:
            print("✓ Google Chrome detected")
        else:
            print("⚠ Google Chrome not found in PATH")
    except:
        try:
            result = subprocess.run(["chrome", "--version"], capture_output=True, text=True)
            if result.returncode == 0:
                print("✓ Google Chrome detected")
            else:
                print("⚠ Google Chrome not found in PATH")
        except:
            print("⚠ Google Chrome not found - please install Chrome browser")
    
    return True

def main():
    """Main setup function"""
    print("="*60)
    print("CHILLCHAIN TEST ENVIRONMENT SETUP")
    print("="*60)
    
    if not check_system_requirements():
        print("\n✗ System requirements not met. Please install required software.")
        return False
    
    print("\nSetting up test environment...")
    
    # Install Python packages
    install_python_packages()
    
    # Install ChromeDriver
    install_chrome_driver()
    
    # Create test directories
    create_test_directories()
    
    print("\n" + "="*60)
    print("SETUP COMPLETE")
    print("="*60)
    print("✓ Test environment is ready!")
    print("\nNext steps:")
    print("1. Start your backend server: cd chillchain-backend && npm start")
    print("2. Start your Flutter web app: flutter run -d chrome --web-port 3000")
    print("3. Run tests: python run_tests.py")
    print("\nFor manual testing:")
    print("- Import chillchain-api-tests.postman_collection.json into Postman")
    print("- Run individual test files as needed")
    
    return True

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)
