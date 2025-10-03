#!/usr/bin/env python3
"""
ChillChain Test Runner
Runs both API tests and Selenium web tests
"""

import subprocess
import sys
import os
import time

def install_requirements():
    """Install required Python packages"""
    print("Installing Python requirements...")
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", "-r", "requirements.txt"])
        print("✓ Requirements installed successfully")
        return True
    except subprocess.CalledProcessError as e:
        print(f"✗ Failed to install requirements: {e}")
        return False

def check_backend_running():
    """Check if backend is running"""
    import requests
    try:
        response = requests.get("http://localhost:5000/api/v1/products", timeout=5)
        if response.status_code in [200, 401]:  # 401 is OK if not authenticated
            print("✓ Backend is running")
            return True
    except:
        pass
    print("✗ Backend is not running on localhost:5000")
    print("Please start your backend server first:")
    print("  cd chillchain-backend")
    print("  npm start")
    return False

def check_frontend_running():
    """Check if frontend is running"""
    import requests
    try:
        response = requests.get("http://localhost:3000", timeout=5)
        if response.status_code == 200:
            print("✓ Frontend is running")
            return True
    except:
        pass
    print("✗ Frontend is not running on localhost:3000")
    print("Please start your Flutter web app first:")
    print("  flutter run -d chrome --web-port 3000")
    return False

def run_api_tests():
    """Run API tests using Postman collection"""
    print("\n" + "="*50)
    print("RUNNING API TESTS")
    print("="*50)
    
    # Check if Newman is installed
    try:
        subprocess.check_call(["newman", "--version"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except (subprocess.CalledProcessError, FileNotFoundError):
        print("Installing Newman (Postman CLI)...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "newman"])
    
    # Run Postman collection
    try:
        subprocess.check_call([
            "newman", "run", "chillchain-api-tests.postman_collection.json",
            "--reporters", "cli", "json",
            "--reporter-json-export", "api_test_results.json"
        ])
        print("✓ API tests completed")
        return True
    except subprocess.CalledProcessError as e:
        print(f"✗ API tests failed: {e}")
        return False

def run_selenium_tests():
    """Run Selenium web tests"""
    print("\n" + "="*50)
    print("RUNNING SELENIUM WEB TESTS")
    print("="*50)
    
    try:
        # Import and run the test suite
        from selenium_tests import run_tests
        run_tests()
        return True
    except Exception as e:
        print(f"✗ Selenium tests failed: {e}")
        return False

def main():
    """Main test runner"""
    print("="*60)
    print("CHILLCHAIN COMPREHENSIVE TEST SUITE")
    print("="*60)
    print("Testing Flutter Web + Node.js Backend + MongoDB Atlas")
    print("="*60)
    
    # Check prerequisites
    print("\n1. Checking prerequisites...")
    
    if not install_requirements():
        return False
    
    if not check_backend_running():
        print("\n⚠ Backend not running. API tests will be skipped.")
        backend_available = False
    else:
        backend_available = True
    
    if not check_frontend_running():
        print("\n⚠ Frontend not running. Selenium tests will be skipped.")
        frontend_available = False
    else:
        frontend_available = True
    
    if not backend_available and not frontend_available:
        print("\n✗ Neither backend nor frontend is running. Cannot run tests.")
        return False
    
    # Run tests
    print("\n2. Running tests...")
    
    api_success = True
    selenium_success = True
    
    if backend_available:
        api_success = run_api_tests()
    
    if frontend_available:
        selenium_success = run_selenium_tests()
    
    # Summary
    print("\n" + "="*60)
    print("TEST SUMMARY")
    print("="*60)
    
    if backend_available:
        print(f"API Tests: {'✓ PASSED' if api_success else '✗ FAILED'}")
    
    if frontend_available:
        print(f"Selenium Tests: {'✓ PASSED' if selenium_success else '✗ FAILED'}")
    
    overall_success = api_success and selenium_success
    print(f"\nOverall Result: {'✓ ALL TESTS PASSED' if overall_success else '✗ SOME TESTS FAILED'}")
    
    print("\n" + "="*60)
    print("NEXT STEPS")
    print("="*60)
    print("1. Check test results above")
    print("2. Review any error messages")
    print("3. Fix issues and re-run tests")
    print("4. Check API_DOCUMENTATION.md for API details")
    
    return overall_success

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)
