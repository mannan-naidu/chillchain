#!/usr/bin/env python3
"""
ChillChain Simple Test Runner
Runs Selenium web tests and basic API tests without Newman dependency
"""

import subprocess
import sys
import os
import time
import requests
import json

def check_backend_running():
    """Check if backend is running"""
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

def test_api_endpoints():
    """Test API endpoints directly with requests"""
    print("\n" + "="*50)
    print("TESTING API ENDPOINTS")
    print("="*50)
    
    api_url = "http://localhost:5000/api/v1"
    results = {}
    
    # Test 1: Products endpoint (public)
    try:
        response = requests.get(f"{api_url}/products", timeout=10)
        if response.status_code == 200:
            print("✓ GET /products - Working")
            results['products_get'] = True
        else:
            print(f"✗ GET /products - Status {response.status_code}")
            results['products_get'] = False
    except Exception as e:
        print(f"✗ GET /products - Error: {str(e)}")
        results['products_get'] = False
    
    # Test 2: Facilities endpoint (public)
    try:
        response = requests.get(f"{api_url}/facilities", timeout=10)
        if response.status_code == 200:
            print("✓ GET /facilities - Working")
            results['facilities_get'] = True
        else:
            print(f"✗ GET /facilities - Status {response.status_code}")
            results['facilities_get'] = False
    except Exception as e:
        print(f"✗ GET /facilities - Error: {str(e)}")
        results['facilities_get'] = False
    
    # Test 3: Authentication endpoint
    try:
        response = requests.post(f"{api_url}/auth/login", 
                               json={"email": "test@example.com", "password": "password123"},
                               timeout=10)
        if response.status_code in [200, 401, 400]:  # 401/400 are expected for invalid credentials
            print("✓ POST /auth/login - Working")
            results['auth_login'] = True
        else:
            print(f"✗ POST /auth/login - Status {response.status_code}")
            results['auth_login'] = False
    except Exception as e:
        print(f"✗ POST /auth/login - Error: {str(e)}")
        results['auth_login'] = False
    
    # Test 4: Registration endpoint
    try:
        response = requests.post(f"{api_url}/auth/register", 
                               json={"name": "Test User", "email": "test@example.com", "password": "password123", "phone": "+1234567890", "userType": "customer"},
                               timeout=10)
        if response.status_code in [201, 400, 409]:  # 400/409 are expected for existing user
            print("✓ POST /auth/register - Working")
            results['auth_register'] = True
        else:
            print(f"✗ POST /auth/register - Status {response.status_code}")
            results['auth_register'] = False
    except Exception as e:
        print(f"✗ POST /auth/register - Error: {str(e)}")
        results['auth_register'] = False
    
    # Test 5: Temperature endpoint
    try:
        response = requests.get(f"{api_url}/temperature/logs/test-facility", timeout=10)
        if response.status_code in [200, 404, 401]:  # 404/401 are expected without auth
            print("✓ GET /temperature/logs - Working")
            results['temperature_logs'] = True
        else:
            print(f"✗ GET /temperature/logs - Status {response.status_code}")
            results['temperature_logs'] = False
    except Exception as e:
        print(f"✗ GET /temperature/logs - Error: {str(e)}")
        results['temperature_logs'] = False
    
    return results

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
    print("CHILLCHAIN SIMPLE TEST SUITE")
    print("="*60)
    print("Testing Flutter Web + Node.js Backend + MongoDB Atlas")
    print("="*60)
    
    # Check prerequisites
    print("\n1. Checking prerequisites...")
    
    backend_available = check_backend_running()
    frontend_available = check_frontend_running()
    
    if not backend_available and not frontend_available:
        print("\n✗ Neither backend nor frontend is running. Cannot run tests.")
        return False
    
    # Run tests
    print("\n2. Running tests...")
    
    api_results = {}
    selenium_success = True
    
    if backend_available:
        api_results = test_api_endpoints()
    
    if frontend_available:
        selenium_success = run_selenium_tests()
    
    # Summary
    print("\n" + "="*60)
    print("TEST SUMMARY")
    print("="*60)
    
    if backend_available:
        working_apis = sum(1 for result in api_results.values() if result)
        total_apis = len(api_results)
        print(f"API Tests: {working_apis}/{total_apis} endpoints working")
        
        print("\nAPI Details:")
        for endpoint, working in api_results.items():
            status = "✓" if working else "✗"
            print(f"  {status} {endpoint}")
    
    if frontend_available:
        print(f"Selenium Tests: {'✓ PASSED' if selenium_success else '✗ FAILED'}")
    
    overall_success = (not api_results or all(api_results.values())) and selenium_success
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
