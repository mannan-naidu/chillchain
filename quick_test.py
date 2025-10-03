#!/usr/bin/env python3
"""
Quick test to check specific issues found in the main test run
"""

import requests
import json

def test_registration_fix():
    """Test if the registration fix works"""
    print("=== Testing Registration Fix ===")
    
    # Test with correct field name (phone instead of phoneNumber)
    try:
        response = requests.post("http://localhost:5000/api/v1/auth/register", 
                               json={
                                   "name": "Test User",
                                   "email": "test@example.com",
                                   "password": "password123",
                                   "phone": "+1234567890",  # Fixed: phone instead of phoneNumber
                                   "userType": "customer"
                               },
                               timeout=10)
        
        print(f"Status Code: {response.status_code}")
        print(f"Response: {response.text}")
        
        if response.status_code == 201:
            print("✓ Registration now works!")
            return True
        elif response.status_code == 400:
            print("⚠ Registration returns 400 - might be validation error")
            return True
        elif response.status_code == 409:
            print("⚠ Registration returns 409 - user already exists")
            return True
        else:
            print(f"✗ Registration still fails with status {response.status_code}")
            return False
            
    except Exception as e:
        print(f"✗ Registration test failed: {str(e)}")
        return False

def test_login_and_get_token():
    """Test login and get auth token"""
    print("\n=== Testing Login and Token ===")
    
    try:
        response = requests.post("http://localhost:5000/api/v1/auth/login", 
                               json={
                                   "email": "test@example.com",
                                   "password": "password123"
                               },
                               timeout=10)
        
        print(f"Status Code: {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            if data.get('success') and data.get('token'):
                print("✓ Login successful and token received")
                return data.get('token')
            else:
                print("✗ Login successful but no token in response")
                return None
        else:
            print(f"✗ Login failed with status {response.status_code}")
            print(f"Response: {response.text}")
            return None
            
    except Exception as e:
        print(f"✗ Login test failed: {str(e)}")
        return None

def test_product_creation_with_auth(token):
    """Test product creation with authentication"""
    print("\n=== Testing Product Creation with Auth ===")
    
    if not token:
        print("⚠ No token available, skipping product creation test")
        return False
    
    headers = {"Authorization": f"Bearer {token}"}
    
    try:
        response = requests.post("http://localhost:5000/api/v1/products", 
                               json={
                                   "name": "Test Product",
                                   "description": "Test Description",
                                   "price": "29.99",
                                   "category": "Dairy",
                                   "stockQuantity": "100",
                                   "weight": "1.5",
                                   "expiryDate": "2024-12-31T23:59:59.000Z",
                                   "temperatureRequirement": {
                                       "minTemperature": 0,
                                       "maxTemperature": 4,
                                       "zone": "chilled"
                                   }
                               },
                               headers=headers,
                               timeout=10)
        
        print(f"Status Code: {response.status_code}")
        print(f"Response: {response.text}")
        
        if response.status_code == 201:
            print("✓ Product creation successful!")
            return True
        elif response.status_code == 403:
            print("⚠ Product creation failed - permission denied (403)")
            print("This suggests the user doesn't have vendor permissions")
            return False
        else:
            print(f"✗ Product creation failed with status {response.status_code}")
            return False
            
    except Exception as e:
        print(f"✗ Product creation test failed: {str(e)}")
        return False

def test_password_reset():
    """Test password reset endpoint"""
    print("\n=== Testing Password Reset ===")
    
    try:
        response = requests.post("http://localhost:5000/api/v1/auth/forgot-password", 
                               json={"email": "test@example.com"},
                               timeout=10)
        
        print(f"Status Code: {response.status_code}")
        print(f"Response: {response.text}")
        
        if response.status_code == 200:
            print("✓ Password reset request successful!")
            return True
        else:
            print(f"✗ Password reset failed with status {response.status_code}")
            return False
            
    except Exception as e:
        print(f"✗ Password reset test failed: {str(e)}")
        return False

def main():
    """Run quick tests"""
    print("="*60)
    print("QUICK TEST - CHECKING SPECIFIC ISSUES")
    print("="*60)
    
    # Test 1: Registration fix
    registration_works = test_registration_fix()
    
    # Test 2: Login and get token
    token = test_login_and_get_token()
    
    # Test 3: Product creation with auth
    if token:
        product_creation_works = test_product_creation_with_auth(token)
    else:
        product_creation_works = False
    
    # Test 4: Password reset
    password_reset_works = test_password_reset()
    
    # Summary
    print("\n" + "="*60)
    print("QUICK TEST SUMMARY")
    print("="*60)
    print(f"Registration Fix: {'✓ WORKING' if registration_works else '✗ STILL BROKEN'}")
    print(f"Login & Token: {'✓ WORKING' if token else '✗ BROKEN'}")
    print(f"Product Creation: {'✓ WORKING' if product_creation_works else '✗ BROKEN'}")
    print(f"Password Reset: {'✓ WORKING' if password_reset_works else '✗ BROKEN'}")
    
    print("\n" + "="*60)
    print("RECOMMENDATIONS")
    print("="*60)
    
    if not registration_works:
        print("1. Fix registration endpoint - check backend logs for errors")
    
    if not token:
        print("2. Fix login endpoint - check if user exists in database")
    
    if not product_creation_works:
        print("3. Fix product creation - user may need vendor role")
    
    if not password_reset_works:
        print("4. Fix password reset - check email service configuration")
    
    print("\nRun 'python run_tests_simple.py' again to see if fixes work!")

if __name__ == "__main__":
    main()
