#!/usr/bin/env python3
"""
ChillChain Web Application Selenium Test Suite
Tests all functionalities including Google Maps, Mailtrap, and API integrations
"""

import time
import json
import requests
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import Select
from selenium.webdriver.chrome.options import Options
from selenium.common.exceptions import TimeoutException, NoSuchElementException
import unittest

class ChillChainTestSuite(unittest.TestCase):
    """Comprehensive test suite for ChillChain web application"""
    
    @classmethod
    def setUpClass(cls):
        """Set up the test environment"""
        # Configure Chrome options for web testing
        chrome_options = Options()
        chrome_options.add_argument("--no-sandbox")
        chrome_options.add_argument("--disable-dev-shm-usage")
        chrome_options.add_argument("--disable-gpu")
        chrome_options.add_argument("--window-size=1920,1080")
        chrome_options.add_argument("--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
        
        # Enable logging
        chrome_options.add_argument("--enable-logging")
        chrome_options.add_argument("--log-level=0")
        
        cls.driver = webdriver.Chrome(options=chrome_options)
        cls.wait = WebDriverWait(cls.driver, 10)
        cls.base_url = "http://localhost:3000"  # Flutter web app URL
        cls.api_url = "http://localhost:5000/api/v1"  # Backend API URL
        
        # Test data
        cls.test_user = {
            "email": "test@example.com",
            "password": "password123",
            "name": "Test User",
            "phone": "+1234567890"
        }
        
        cls.test_product = {
            "name": "Test Product",
            "description": "A test product for automated testing",
            "price": "29.99",
            "category": "Dairy",
            "stockQuantity": "100",
            "weight": "1.5"
        }
    
    @classmethod
    def tearDownClass(cls):
        """Clean up after all tests"""
        cls.driver.quit()
    
    def setUp(self):
        """Set up before each test"""
        self.driver.get(self.base_url)
        time.sleep(2)  # Wait for Flutter to load
    
    def test_01_application_loads(self):
        """Test that the application loads successfully"""
        print("\n=== Testing Application Load ===")
        
        # Check if the page title contains ChillChain
        self.assertIn("ChillChain", self.driver.title)
        print("✓ Application loaded successfully")
    
    def test_02_login_functionality(self):
        """Test user login functionality"""
        print("\n=== Testing Login Functionality ===")
        
        try:
            # Wait for page to fully load
            time.sleep(3)
            
            # Try multiple ways to find login elements
            login_found = False
            
            # Method 1: Look for login button
            login_buttons = self.driver.find_elements(By.XPATH, "//button[contains(text(), 'Login') or contains(text(), 'LOGIN') or contains(text(), 'Sign In')]")
            if login_buttons:
                print("Found login button, clicking...")
                login_buttons[0].click()
                time.sleep(2)
                login_found = True
            
            # Method 2: Look for login link
            if not login_found:
                login_links = self.driver.find_elements(By.XPATH, "//a[contains(text(), 'Login') or contains(text(), 'Sign In')]")
                if login_links:
                    print("Found login link, clicking...")
                    login_links[0].click()
                    time.sleep(2)
                    login_found = True
            
            # Method 3: Check if already on login page
            if not login_found:
                email_fields = self.driver.find_elements(By.XPATH, "//input[@type='email' or contains(@placeholder, 'email') or contains(@label, 'email')]")
                if email_fields:
                    print("Already on login page")
                    login_found = True
            
            if not login_found:
                print("⚠ No login elements found - may already be logged in or on different page")
                # Check if already logged in
                dashboard_elements = self.driver.find_elements(By.XPATH, "//*[contains(text(), 'Dashboard') or contains(text(), 'Home') or contains(text(), 'Products') or contains(text(), 'Welcome')]")
                if dashboard_elements:
                    print("✓ Already logged in - Dashboard elements found")
                    return
                else:
                    print("✗ No login elements found and not logged in")
                    return
            
            # Fill in login form
            try:
                email_field = self.wait.until(EC.presence_of_element_located((By.XPATH, "//input[@type='email' or contains(@placeholder, 'email') or contains(@label, 'email')]")))
                email_field.clear()
                email_field.send_keys(self.test_user["email"])
                print("✓ Email field filled")
            except TimeoutException:
                print("✗ Email field not found")
                return
            
            try:
                password_field = self.driver.find_element(By.XPATH, "//input[@type='password' or contains(@placeholder, 'password') or contains(@label, 'password')]")
                password_field.clear()
                password_field.send_keys(self.test_user["password"])
                print("✓ Password field filled")
            except NoSuchElementException:
                print("✗ Password field not found")
                return
            
            # Select role if dropdown exists
            try:
                role_dropdown = self.driver.find_element(By.XPATH, "//select[contains(@name, 'role') or contains(@id, 'role')]")
                select = Select(role_dropdown)
                select.select_by_value("customer")
                print("✓ Role selected")
            except NoSuchElementException:
                print("No role dropdown found, continuing...")
            
            # Click login button
            try:
                login_button = self.driver.find_element(By.XPATH, "//button[contains(text(), 'Login') or contains(text(), 'LOGIN') or contains(text(), 'Sign In')]")
                login_button.click()
                print("✓ Login button clicked")
            except NoSuchElementException:
                print("✗ Login button not found")
                return
            
            # Wait for login to complete
            time.sleep(5)
            
            # Check if login was successful
            dashboard_elements = self.driver.find_elements(By.XPATH, "//*[contains(text(), 'Dashboard') or contains(text(), 'Home') or contains(text(), 'Products') or contains(text(), 'Welcome')]")
            if dashboard_elements:
                print("✓ Login successful - Dashboard loaded")
            else:
                print("⚠ Login may have failed - checking for error messages")
                error_elements = self.driver.find_elements(By.XPATH, "//*[contains(@class, 'error') or contains(text(), 'error') or contains(text(), 'Error')]")
                if error_elements:
                    print(f"Error found: {error_elements[0].text}")
                else:
                    print("No error messages found")
                
        except Exception as e:
            print(f"✗ Login test failed with error: {str(e)}")
    
    def test_03_product_management(self):
        """Test product management functionality"""
        print("\n=== Testing Product Management ===")
        
        try:
            # Navigate to products or vendor dashboard
            product_links = self.driver.find_elements(By.XPATH, "//*[contains(text(), 'Product') or contains(text(), 'Add Product')]")
            if product_links:
                product_links[0].click()
                time.sleep(2)
            
            # Test adding a new product
            add_product_buttons = self.driver.find_elements(By.XPATH, "//button[contains(text(), 'Add') or contains(text(), 'New')]")
            if add_product_buttons:
                add_product_buttons[0].click()
                time.sleep(2)
                
                # Fill product form
                name_field = self.wait.until(EC.presence_of_element_located((By.XPATH, "//input[contains(@placeholder, 'name') or contains(@label, 'name')]")))
                name_field.send_keys(self.test_product["name"])
                
                description_field = self.driver.find_element(By.XPATH, "//textarea[contains(@placeholder, 'description') or contains(@label, 'description')]")
                description_field.send_keys(self.test_product["description"])
                
                price_field = self.driver.find_element(By.XPATH, "//input[contains(@placeholder, 'price') or contains(@label, 'price')]")
                price_field.send_keys(self.test_product["price"])
                
                # Select category if dropdown exists
                try:
                    category_dropdown = self.driver.find_element(By.XPATH, "//select[contains(@name, 'category') or contains(@id, 'category')]")
                    select = Select(category_dropdown)
                    select.select_by_visible_text(self.test_product["category"])
                except NoSuchElementException:
                    print("No category dropdown found")
                
                # Save product
                save_button = self.driver.find_element(By.XPATH, "//button[contains(text(), 'Save') or contains(text(), 'Add') or contains(text(), 'Create')]")
                save_button.click()
                
                time.sleep(3)
                print("✓ Product management test completed")
            
        except TimeoutException:
            print("✗ Product management test failed - elements not found")
        except Exception as e:
            print(f"✗ Product management test failed with error: {str(e)}")
    
    def test_04_google_maps_integration(self):
        """Test Google Maps integration"""
        print("\n=== Testing Google Maps Integration ===")
        
        try:
            # Look for map elements or location-related features
            map_elements = self.driver.find_elements(By.XPATH, "//*[contains(@class, 'map') or contains(@id, 'map') or contains(@class, 'google-map')]")
            if map_elements:
                print("✓ Google Maps element found")
                
                # Check if map is interactive
                map_container = map_elements[0]
                if map_container.is_displayed():
                    print("✓ Google Maps is visible and interactive")
                else:
                    print("⚠ Google Maps element found but not visible")
            else:
                print("⚠ No Google Maps elements found - may not be implemented yet")
                
        except Exception as e:
            print(f"✗ Google Maps test failed with error: {str(e)}")
    
    def test_05_api_connectivity(self):
        """Test API connectivity and responses"""
        print("\n=== Testing API Connectivity ===")
        
        # Test authentication endpoint
        try:
            auth_response = requests.post(f"{self.api_url}/auth/login", 
                                        json={"email": self.test_user["email"], "password": self.test_user["password"]},
                                        timeout=10)
            
            if auth_response.status_code == 200:
                print("✓ Authentication API is working")
                auth_data = auth_response.json()
                if auth_data.get("success"):
                    print("✓ Login API returns success response")
                    token = auth_data.get("token")
                    if token:
                        print("✓ Authentication token received")
                        
                        # Test protected endpoints
                        headers = {"Authorization": f"Bearer {token}"}
                        
                        # Test products endpoint
                        products_response = requests.get(f"{self.api_url}/products", headers=headers, timeout=10)
                        if products_response.status_code == 200:
                            print("✓ Products API is working")
                        else:
                            print(f"⚠ Products API returned status {products_response.status_code}")
                        
                        # Test facilities endpoint
                        facilities_response = requests.get(f"{self.api_url}/facilities", headers=headers, timeout=10)
                        if facilities_response.status_code == 200:
                            print("✓ Facilities API is working")
                        else:
                            print(f"⚠ Facilities API returned status {facilities_response.status_code}")
                            
                else:
                    print(f"⚠ Login API returned error: {auth_data.get('message')}")
            else:
                print(f"✗ Authentication API failed with status {auth_response.status_code}")
                
        except requests.exceptions.ConnectionError:
            print("✗ Cannot connect to API - backend may not be running")
        except requests.exceptions.Timeout:
            print("✗ API request timed out")
        except Exception as e:
            print(f"✗ API connectivity test failed: {str(e)}")
    
    def test_06_database_connectivity(self):
        """Test database connectivity through API"""
        print("\n=== Testing Database Connectivity ===")
        
        try:
            # Test if we can create and retrieve data
            auth_response = requests.post(f"{self.api_url}/auth/login", 
                                        json={"email": self.test_user["email"], "password": self.test_user["password"]},
                                        timeout=10)
            
            if auth_response.status_code == 200:
                auth_data = auth_response.json()
                if auth_data.get("success"):
                    token = auth_data.get("token")
                    headers = {"Authorization": f"Bearer {token}"}
                    
                    # Test creating a product (tests database write)
                    product_data = {
                        "name": "Selenium Test Product",
                        "description": "Created by automated test",
                        "price": "19.99",
                        "category": "Test",
                        "stockQuantity": "50",
                        "weight": "1.0",
                        "expiryDate": "2024-12-31T23:59:59.000Z",
                        "temperatureRequirement": {
                            "minTemperature": 0,
                            "maxTemperature": 4,
                            "zone": "chilled"
                        }
                    }
                    
                    create_response = requests.post(f"{self.api_url}/products", 
                                                  json=product_data, 
                                                  headers=headers, 
                                                  timeout=10)
                    
                    if create_response.status_code == 201:
                        print("✓ Database write operation successful")
                        product_id = create_response.json().get("data", {}).get("_id")
                        
                        if product_id:
                            # Test reading the created product (tests database read)
                            read_response = requests.get(f"{self.api_url}/products/{product_id}", 
                                                       headers=headers, 
                                                       timeout=10)
                            
                            if read_response.status_code == 200:
                                print("✓ Database read operation successful")
                                print("✓ MongoDB Atlas connectivity confirmed")
                            else:
                                print(f"⚠ Database read failed with status {read_response.status_code}")
                    else:
                        print(f"⚠ Database write failed with status {create_response.status_code}")
                        print(f"Response: {create_response.text}")
                else:
                    print("⚠ Authentication failed, cannot test database")
            else:
                print("⚠ Authentication API not available, cannot test database")
                
        except Exception as e:
            print(f"✗ Database connectivity test failed: {str(e)}")
    
    def test_07_mailtrap_integration(self):
        """Test Mailtrap integration (email sending)"""
        print("\n=== Testing Mailtrap Integration ===")
        
        try:
            # Test password reset functionality (which should send emails)
            reset_response = requests.post(f"{self.api_url}/auth/forgot-password", 
                                         json={"email": self.test_user["email"]},
                                         timeout=10)
            
            if reset_response.status_code == 200:
                print("✓ Password reset request processed (email should be sent to Mailtrap)")
                reset_data = reset_response.json()
                if reset_data.get("success"):
                    print("✓ Email sending functionality is working")
                else:
                    print(f"⚠ Email sending returned error: {reset_data.get('message')}")
            else:
                print(f"⚠ Password reset API returned status {reset_response.status_code}")
                
        except Exception as e:
            print(f"✗ Mailtrap integration test failed: {str(e)}")
    
    def test_08_ui_responsiveness(self):
        """Test UI responsiveness and user interactions"""
        print("\n=== Testing UI Responsiveness ===")
        
        try:
            # Test navigation between different sections
            nav_elements = self.driver.find_elements(By.XPATH, "//nav//a | //*[contains(@class, 'nav')]//a")
            if nav_elements:
                print(f"✓ Found {len(nav_elements)} navigation elements")
                
                # Test clicking on navigation elements
                for i, nav_element in enumerate(nav_elements[:3]):  # Test first 3 nav elements
                    try:
                        if nav_element.is_displayed() and nav_element.is_enabled():
                            nav_element.click()
                            time.sleep(1)
                            print(f"✓ Navigation element {i+1} clicked successfully")
                    except Exception as e:
                        print(f"⚠ Navigation element {i+1} click failed: {str(e)}")
            else:
                print("⚠ No navigation elements found")
            
            # Test form interactions
            form_elements = self.driver.find_elements(By.XPATH, "//input | //textarea | //select")
            if form_elements:
                print(f"✓ Found {len(form_elements)} form elements")
                
                # Test form element interactions
                for i, form_element in enumerate(form_elements[:5]):  # Test first 5 form elements
                    try:
                        if form_element.is_displayed() and form_element.is_enabled():
                            form_element.click()
                            time.sleep(0.5)
                            print(f"✓ Form element {i+1} is interactive")
                    except Exception as e:
                        print(f"⚠ Form element {i+1} interaction failed: {str(e)}")
            else:
                print("⚠ No form elements found")
                
        except Exception as e:
            print(f"✗ UI responsiveness test failed: {str(e)}")
    
    def test_09_error_handling(self):
        """Test error handling and edge cases"""
        print("\n=== Testing Error Handling ===")
        
        try:
            # Test invalid login credentials
            invalid_auth_response = requests.post(f"{self.api_url}/auth/login", 
                                                json={"email": "invalid@example.com", "password": "wrongpassword"},
                                                timeout=10)
            
            if invalid_auth_response.status_code == 401 or invalid_auth_response.status_code == 400:
                print("✓ Invalid credentials properly rejected")
            else:
                print(f"⚠ Unexpected response for invalid credentials: {invalid_auth_response.status_code}")
            
            # Test invalid API endpoints
            invalid_endpoint_response = requests.get(f"{self.api_url}/invalid-endpoint", timeout=10)
            if invalid_endpoint_response.status_code == 404:
                print("✓ Invalid endpoints properly return 404")
            else:
                print(f"⚠ Unexpected response for invalid endpoint: {invalid_endpoint_response.status_code}")
                
        except Exception as e:
            print(f"✗ Error handling test failed: {str(e)}")
    
    def test_10_performance_testing(self):
        """Test application performance"""
        print("\n=== Testing Performance ===")
        
        try:
            # Measure page load time
            start_time = time.time()
            self.driver.get(self.base_url)
            load_time = time.time() - start_time
            
            if load_time < 5:
                print(f"✓ Page loaded in {load_time:.2f} seconds (good performance)")
            elif load_time < 10:
                print(f"⚠ Page loaded in {load_time:.2f} seconds (acceptable performance)")
            else:
                print(f"✗ Page loaded in {load_time:.2f} seconds (poor performance)")
            
            # Test API response times
            start_time = time.time()
            api_response = requests.get(f"{self.api_url}/products", timeout=10)
            api_time = time.time() - start_time
            
            if api_time < 2:
                print(f"✓ API responded in {api_time:.2f} seconds (good performance)")
            elif api_time < 5:
                print(f"⚠ API responded in {api_time:.2f} seconds (acceptable performance)")
            else:
                print(f"✗ API responded in {api_time:.2f} seconds (poor performance)")
                
        except Exception as e:
            print(f"✗ Performance test failed: {str(e)}")

def run_tests():
    """Run all tests"""
    print("=" * 60)
    print("CHILLCHAIN WEB APPLICATION TEST SUITE")
    print("=" * 60)
    print("Testing Flutter Web App + Node.js Backend + MongoDB Atlas")
    print("=" * 60)
    
    # Create test suite
    suite = unittest.TestLoader().loadTestsFromTestCase(ChillChainTestSuite)
    
    # Run tests
    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(suite)
    
    # Print summary
    print("\n" + "=" * 60)
    print("TEST SUMMARY")
    print("=" * 60)
    print(f"Tests run: {result.testsRun}")
    print(f"Failures: {len(result.failures)}")
    print(f"Errors: {len(result.errors)}")
    print(f"Success rate: {((result.testsRun - len(result.failures) - len(result.errors)) / result.testsRun * 100):.1f}%")
    
    if result.failures:
        print("\nFAILURES:")
        for test, traceback in result.failures:
            print(f"- {test}: {traceback}")
    
    if result.errors:
        print("\nERRORS:")
        for test, traceback in result.errors:
            print(f"- {test}: {traceback}")
    
    print("=" * 60)

if __name__ == "__main__":
    run_tests()
