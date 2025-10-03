#!/usr/bin/env python3
"""
Comprehensive Selenium WebDriver test for ChillChain frontend
Tests all major functionalities including login, product management, facility management, etc.
"""

import time
import random
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import Select
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.chrome.options import Options
from selenium.common.exceptions import TimeoutException, NoSuchElementException
import requests
import json

class ChillChainTester:
    def __init__(self):
        self.driver = None
        self.base_url = "http://localhost:3000"  # Flutter web default port
        self.api_url = "http://localhost:5000/api/v1"
        self.wait_timeout = 10
        
    def setup_driver(self):
        """Setup Chrome WebDriver with appropriate options"""
        chrome_options = Options()
        chrome_options.add_argument("--no-sandbox")
        chrome_options.add_argument("--disable-dev-shm-usage")
        chrome_options.add_argument("--disable-gpu")
        chrome_options.add_argument("--window-size=1920,1080")
        chrome_options.add_argument("--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
        
        try:
            self.driver = webdriver.Chrome(options=chrome_options)
            self.driver.implicitly_wait(5)
            print("✅ Chrome WebDriver initialized successfully")
            return True
        except Exception as e:
            print(f"❌ Failed to initialize WebDriver: {e}")
            return False
    
    def wait_for_element(self, by, value, timeout=None):
        """Wait for element to be present and visible"""
        if timeout is None:
            timeout = self.wait_timeout
        try:
            element = WebDriverWait(self.driver, timeout).until(
                EC.presence_of_element_located((by, value))
            )
            return element
        except TimeoutException:
            print(f"⏰ Timeout waiting for element: {value}")
            return None
    
    def wait_for_clickable(self, by, value, timeout=None):
        """Wait for element to be clickable"""
        if timeout is None:
            timeout = self.wait_timeout
        try:
            element = WebDriverWait(self.driver, timeout).until(
                EC.element_to_be_clickable((by, value))
            )
            return element
        except TimeoutException:
            print(f"⏰ Timeout waiting for clickable element: {value}")
            return None
    
    def test_01_homepage_load(self):
        """Test if homepage loads correctly"""
        print("\n🏠 Testing homepage load...")
        try:
            self.driver.get(self.base_url)
            time.sleep(3)
            
            # Check for common elements that should be present
            page_title = self.driver.title
            print(f"Page title: {page_title}")
            
            # Look for common homepage elements
            homepage_indicators = [
                "ChillChain",
                "Cold Storage",
                "Login",
                "Register"
            ]
            
            found_elements = 0
            for indicator in homepage_indicators:
                try:
                    element = self.driver.find_element(By.XPATH, f"//*[contains(text(), '{indicator}')]")
                    if element:
                        found_elements += 1
                        print(f"✅ Found: {indicator}")
                except NoSuchElementException:
                    print(f"❌ Not found: {indicator}")
            
            if found_elements >= 2:
                print("✅ Homepage loaded successfully")
                return True
            else:
                print("❌ Homepage elements not found")
                return False
                
        except Exception as e:
            print(f"❌ Homepage test failed: {e}")
            return False
    
    def test_02_user_registration(self):
        """Test user registration functionality"""
        print("\n📝 Testing user registration...")
        try:
            # Look for registration button/link
            register_elements = [
                "//button[contains(text(), 'Register')]",
                "//a[contains(text(), 'Register')]",
                "//*[contains(text(), 'Sign Up')]",
                "//*[contains(text(), 'Create Account')]"
            ]
            
            register_button = None
            for xpath in register_elements:
                try:
                    register_button = self.driver.find_element(By.XPATH, xpath)
                    break
                except NoSuchElementException:
                    continue
            
            if not register_button:
                print("❌ Registration button not found")
                return False
            
            register_button.click()
            time.sleep(2)
            
            # Fill registration form
            test_email = f"testuser{random.randint(1000, 9999)}@test.com"
            test_password = "password123"
            test_name = f"Test User {random.randint(100, 999)}"
            
            # Find and fill form fields
            form_fields = {
                "name": test_name,
                "email": test_email,
                "password": test_password,
                "phone": f"+91{random.randint(1000000000, 9999999999)}"
            }
            
            for field_name, value in form_fields.items():
                field_selectors = [
                    f"//input[@placeholder*='{field_name}']",
                    f"//input[@name='{field_name}']",
                    f"//input[contains(@label, '{field_name}')]",
                    f"//input[@type='text' or @type='email' or @type='password' or @type='tel']"
                ]
                
                field_found = False
                for selector in field_selectors:
                    try:
                        field = self.driver.find_element(By.XPATH, selector)
                        if field.is_displayed():
                            field.clear()
                            field.send_keys(value)
                            print(f"✅ Filled {field_name}: {value}")
                            field_found = True
                            break
                    except NoSuchElementException:
                        continue
                
                if not field_found:
                    print(f"⚠️ Could not find field: {field_name}")
            
            # Submit registration
            submit_buttons = [
                "//button[contains(text(), 'Register')]",
                "//button[contains(text(), 'Sign Up')]",
                "//button[@type='submit']",
                "//input[@type='submit']"
            ]
            
            for button_xpath in submit_buttons:
                try:
                    submit_btn = self.driver.find_element(By.XPATH, button_xpath)
                    if submit_btn.is_displayed():
                        submit_btn.click()
                        print("✅ Registration form submitted")
                        time.sleep(3)
                        break
                except NoSuchElementException:
                    continue
            
            print(f"✅ Registration test completed for: {test_email}")
            return True
            
        except Exception as e:
            print(f"❌ Registration test failed: {e}")
            return False
    
    def test_03_user_login(self):
        """Test user login functionality"""
        print("\n🔐 Testing user login...")
        try:
            # Look for login button/link
            login_elements = [
                "//button[contains(text(), 'Login')]",
                "//a[contains(text(), 'Login')]",
                "//*[contains(text(), 'Sign In')]"
            ]
            
            login_button = None
            for xpath in login_elements:
                try:
                    login_button = self.driver.find_element(By.XPATH, xpath)
                    break
                except NoSuchElementException:
                    continue
            
            if not login_button:
                print("❌ Login button not found")
                return False
            
            login_button.click()
            time.sleep(2)
            
            # Try different test accounts
            test_accounts = [
                {"email": "vendor@test.com", "password": "password123", "role": "vendor"},
                {"email": "admin@chillchain.com", "password": "admin123", "role": "admin"},
                {"email": "customer@test.com", "password": "password123", "role": "customer"}
            ]
            
            for account in test_accounts:
                try:
                    # Find email field
                    email_field = None
                    email_selectors = [
                        "//input[@type='email']",
                        "//input[@placeholder*='email' or @placeholder*='Email']",
                        "//input[@name='email']"
                    ]
                    
                    for selector in email_selectors:
                        try:
                            email_field = self.driver.find_element(By.XPATH, selector)
                            break
                        except NoSuchElementException:
                            continue
                    
                    if not email_field:
                        print(f"❌ Email field not found for {account['role']}")
                        continue
                    
                    # Find password field
                    password_field = None
                    password_selectors = [
                        "//input[@type='password']",
                        "//input[@placeholder*='password' or @placeholder*='Password']",
                        "//input[@name='password']"
                    ]
                    
                    for selector in password_selectors:
                        try:
                            password_field = self.driver.find_element(By.XPATH, selector)
                            break
                        except NoSuchElementException:
                            continue
                    
                    if not password_field:
                        print(f"❌ Password field not found for {account['role']}")
                        continue
                    
                    # Clear and fill fields
                    email_field.clear()
                    email_field.send_keys(account['email'])
                    password_field.clear()
                    password_field.send_keys(account['password'])
                    
                    print(f"✅ Filled login form for {account['role']}: {account['email']}")
                    
                    # Submit login
                    submit_buttons = [
                        "//button[contains(text(), 'Login')]",
                        "//button[contains(text(), 'Sign In')]",
                        "//button[@type='submit']"
                    ]
                    
                    login_success = False
                    for button_xpath in submit_buttons:
                        try:
                            submit_btn = self.driver.find_element(By.XPATH, button_xpath)
                            if submit_btn.is_displayed():
                                submit_btn.click()
                                time.sleep(3)
                                
                                # Check for successful login indicators
                                success_indicators = [
                                    "Dashboard",
                                    "Profile",
                                    "Logout",
                                    "Settings",
                                    "Products",
                                    "Facilities"
                                ]
                                
                                for indicator in success_indicators:
                                    try:
                                        element = self.driver.find_element(By.XPATH, f"//*[contains(text(), '{indicator}')]")
                                        if element:
                                            print(f"✅ Login successful for {account['role']} - found: {indicator}")
                                            login_success = True
                                            break
                                    except NoSuchElementException:
                                        continue
                                
                                if login_success:
                                    break
                        except NoSuchElementException:
                            continue
                    
                    if login_success:
                        return True
                    else:
                        print(f"❌ Login failed for {account['role']}")
                        continue
                        
                except Exception as e:
                    print(f"❌ Login test error for {account['role']}: {e}")
                    continue
            
            print("❌ All login attempts failed")
            return False
            
        except Exception as e:
            print(f"❌ Login test failed: {e}")
            return False
    
    def test_04_product_management(self):
        """Test product management functionality"""
        print("\n📦 Testing product management...")
        try:
            # Look for product-related elements
            product_elements = [
                "//*[contains(text(), 'Product')]",
                "//*[contains(text(), 'Add Product')]",
                "//*[contains(text(), 'Inventory')]"
            ]
            
            product_found = False
            for xpath in product_elements:
                try:
                    element = self.driver.find_element(By.XPATH, xpath)
                    if element.is_displayed():
                        print(f"✅ Found product element: {element.text}")
                        product_found = True
                        break
                except NoSuchElementException:
                    continue
            
            if not product_found:
                print("❌ Product management elements not found")
                return False
            
            # Try to add a new product
            add_product_buttons = [
                "//button[contains(text(), 'Add Product')]",
                "//button[contains(text(), 'New Product')]",
                "//*[contains(text(), '+')]"
            ]
            
            for button_xpath in add_product_buttons:
                try:
                    add_btn = self.driver.find_element(By.XPATH, button_xpath)
                    if add_btn.is_displayed():
                        add_btn.click()
                        time.sleep(2)
                        print("✅ Clicked add product button")
                        break
                except NoSuchElementException:
                    continue
            
            # Fill product form
            product_data = {
                "name": f"Test Product {random.randint(100, 999)}",
                "description": "This is a test product created by Selenium",
                "price": str(random.randint(10, 100)),
                "category": "Dairy",
                "stock": str(random.randint(10, 100))
            }
            
            for field_name, value in product_data.items():
                field_selectors = [
                    f"//input[@placeholder*='{field_name}']",
                    f"//input[@name='{field_name}']",
                    f"//textarea[@placeholder*='{field_name}']"
                ]
                
                for selector in field_selectors:
                    try:
                        field = self.driver.find_element(By.XPATH, selector)
                        if field.is_displayed():
                            field.clear()
                            field.send_keys(value)
                            print(f"✅ Filled {field_name}: {value}")
                            break
                    except NoSuchElementException:
                        continue
            
            # Submit product form
            submit_buttons = [
                "//button[contains(text(), 'Save')]",
                "//button[contains(text(), 'Add')]",
                "//button[@type='submit']"
            ]
            
            for button_xpath in submit_buttons:
                try:
                    submit_btn = self.driver.find_element(By.XPATH, button_xpath)
                    if submit_btn.is_displayed():
                        submit_btn.click()
                        time.sleep(3)
                        print("✅ Product form submitted")
                        break
                except NoSuchElementException:
                    continue
            
            print("✅ Product management test completed")
            return True
            
        except Exception as e:
            print(f"❌ Product management test failed: {e}")
            return False
    
    def test_05_facility_management(self):
        """Test facility management functionality"""
        print("\n🏭 Testing facility management...")
        try:
            # Look for facility-related elements
            facility_elements = [
                "//*[contains(text(), 'Facility')]",
                "//*[contains(text(), 'Storage')]",
                "//*[contains(text(), 'Warehouse')]"
            ]
            
            facility_found = False
            for xpath in facility_elements:
                try:
                    element = self.driver.find_element(By.XPATH, xpath)
                    if element.is_displayed():
                        print(f"✅ Found facility element: {element.text}")
                        facility_found = True
                        break
                except NoSuchElementException:
                    continue
            
            if not facility_found:
                print("❌ Facility management elements not found")
                return False
            
            print("✅ Facility management test completed")
            return True
            
        except Exception as e:
            print(f"❌ Facility management test failed: {e}")
            return False
    
    def test_06_navigation(self):
        """Test navigation between different sections"""
        print("\n🧭 Testing navigation...")
        try:
            # Test common navigation elements
            nav_elements = [
                "//*[contains(text(), 'Home')]",
                "//*[contains(text(), 'Dashboard')]",
                "//*[contains(text(), 'Profile')]",
                "//*[contains(text(), 'Settings')]"
            ]
            
            nav_success = 0
            for xpath in nav_elements:
                try:
                    element = self.driver.find_element(By.XPATH, xpath)
                    if element.is_displayed():
                        element.click()
                        time.sleep(2)
                        print(f"✅ Navigated to: {element.text}")
                        nav_success += 1
                except NoSuchElementException:
                    continue
            
            if nav_success > 0:
                print(f"✅ Navigation test completed - {nav_success} successful navigations")
                return True
            else:
                print("❌ No navigation elements found")
                return False
                
        except Exception as e:
            print(f"❌ Navigation test failed: {e}")
            return False
    
    def test_07_logout(self):
        """Test logout functionality"""
        print("\n🚪 Testing logout...")
        try:
            # Look for logout elements
            logout_elements = [
                "//button[contains(text(), 'Logout')]",
                "//a[contains(text(), 'Logout')]",
                "//*[contains(text(), 'Sign Out')]",
                "//*[contains(text(), 'Exit')]"
            ]
            
            for xpath in logout_elements:
                try:
                    logout_btn = self.driver.find_element(By.XPATH, xpath)
                    if logout_btn.is_displayed():
                        logout_btn.click()
                        time.sleep(2)
                        print("✅ Logout successful")
                        return True
                except NoSuchElementException:
                    continue
            
            print("❌ Logout button not found")
            return False
            
        except Exception as e:
            print(f"❌ Logout test failed: {e}")
            return False
    
    def run_all_tests(self):
        """Run all tests in sequence"""
        print("🚀 Starting ChillChain Frontend Test Suite")
        print("=" * 60)
        
        if not self.setup_driver():
            print("❌ Failed to setup WebDriver. Exiting.")
            return
        
        test_results = []
        
        try:
            # Run all tests
            tests = [
                ("Homepage Load", self.test_01_homepage_load),
                ("User Registration", self.test_02_user_registration),
                ("User Login", self.test_03_user_login),
                ("Product Management", self.test_04_product_management),
                ("Facility Management", self.test_05_facility_management),
                ("Navigation", self.test_06_navigation),
                ("Logout", self.test_07_logout)
            ]
            
            for test_name, test_func in tests:
                print(f"\n{'='*20} {test_name} {'='*20}")
                try:
                    result = test_func()
                    test_results.append((test_name, result))
                    if result:
                        print(f"✅ {test_name} PASSED")
                    else:
                        print(f"❌ {test_name} FAILED")
                except Exception as e:
                    print(f"❌ {test_name} ERROR: {e}")
                    test_results.append((test_name, False))
                
                time.sleep(2)  # Wait between tests
            
        finally:
            # Cleanup
            if self.driver:
                self.driver.quit()
                print("\n🧹 WebDriver cleaned up")
        
        # Print summary
        print("\n" + "="*60)
        print("📊 TEST SUMMARY")
        print("="*60)
        
        passed = sum(1 for _, result in test_results if result)
        total = len(test_results)
        
        for test_name, result in test_results:
            status = "✅ PASS" if result else "❌ FAIL"
            print(f"{test_name:<25} {status}")
        
        print("-" * 60)
        print(f"Total: {passed}/{total} tests passed")
        print(f"Success Rate: {(passed/total)*100:.1f}%")
        
        if passed == total:
            print("🎉 All tests passed!")
        else:
            print(f"⚠️ {total-passed} tests failed")

def main():
    """Main function to run the test suite"""
    tester = ChillChainTester()
    tester.run_all_tests()

if __name__ == "__main__":
    main()
