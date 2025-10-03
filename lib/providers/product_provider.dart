import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../services/product_service.dart';
import 'package:flutter/widgets.dart';
import '../services/api_service.dart';
import 'package:image_picker/image_picker.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();

  // Product lists
  List<Product> _products = [];
  List<Product> _featuredProducts = [];
  List<Product> _recommendedProducts = [];

  // Cart items
  List<OrderItem> _cartItems = [];

  // Loading and error states
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get products => _products;
  List<Product> get featuredProducts => _featuredProducts;
  List<Product> get recommendedProducts => _recommendedProducts;
  List<OrderItem> get cartItems => _cartItems;
  int get cartItemCount => _cartItems.length;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get cartSubtotal {
    if (_cartItems.isEmpty) return 0.0;
    return _cartItems.fold(0.0, (total, item) => total + item.subtotal);
  }

  // Replace your initialize method with this:
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getProducts();

      if (response['success'] == true) {
        final List<dynamic> productsData = response['data'];
        _products = productsData.map((json) => Product.fromJson(json)).toList();
        _error = null;
      } else {
        _error = response['message'] ?? 'Failed to load products';
      }
    } catch (e) {
      _error = 'Network error: ${e.toString()}';
      print('Error loading products: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Private methods that don't notify listeners

  // Fetch products by category
  Future<List<Product>> fetchProductsByCategory(String category) async {
    _setLoading(true);
    _clearError();

    try {
      final products = await _productService.getProductsByCategory(category);
      _setLoading(false);
      return products;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return [];
    }
  }

  // Fetch products by temperature zone
  Future<List<Product>> fetchProductsByTemperatureZone(
      TemperatureZone zone) async {
    _setLoading(true);
    _clearError();

    try {
      final products = await _productService.getProductsByTemperatureZone(zone);
      _setLoading(false);
      return products;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return [];
    }
  }

  // Get product by ID
  Future<Product?> getProductById(String id) async {
    // First check if it's already in our lists
    Product? product = _findProductInLists(id);
    if (product != null) return product;

    _setLoading(true);
    _clearError();

    try {
      product = await _productService.getProductById(id);
      _setLoading(false);
      return product;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return null;
    }
  }

  // Find a product in the existing lists
  Product? _findProductInLists(String id) {
    // Check in main products list
    final productIndex = _products.indexWhere((p) => p.id == id);
    if (productIndex != -1) return _products[productIndex];

    // Check in featured products list
    final featuredIndex = _featuredProducts.indexWhere((p) => p.id == id);
    if (featuredIndex != -1) return _featuredProducts[featuredIndex];

    // Check in recommended products list
    final recommendedIndex = _recommendedProducts.indexWhere((p) => p.id == id);
    if (recommendedIndex != -1) return _recommendedProducts[recommendedIndex];

    return null;
  }

  // Cart operations

  // Add to cart
  void addToCart(Product product, int quantity) {
    // Check if the product is already in the cart
    final existingIndex =
        _cartItems.indexWhere((item) => item.productId == product.id);

    if (existingIndex != -1) {
      // Update quantity if the product is already in the cart
      final existingItem = _cartItems[existingIndex];
      final updatedItem = OrderItem(
        productId: existingItem.productId,
        quantity: existingItem.quantity + quantity,
        price: existingItem.price,
        temperatureRequirement: existingItem.temperatureRequirement,
      );

      _cartItems[existingIndex] = updatedItem;
    } else {
      // Add new item to cart
      _cartItems.add(
        OrderItem(
          productId: product.id,
          quantity: quantity,
          price: product.price,
          temperatureRequirement: product.temperatureRequirement,
        ),
      );
    }

    notifyListeners();
  }

  // Update cart item quantity
  void updateCartItemQuantity(String productId, int quantity) {
    final index = _cartItems.indexWhere((item) => item.productId == productId);

    if (index != -1) {
      if (quantity <= 0) {
        // Remove the item if quantity is 0 or less
        _cartItems.removeAt(index);
      } else {
        // Update the quantity
        final item = _cartItems[index];
        final updatedItem = OrderItem(
          productId: item.productId,
          quantity: quantity,
          price: item.price,
          temperatureRequirement: item.temperatureRequirement,
        );

        _cartItems[index] = updatedItem;
      }

      notifyListeners();
    }
  }

  // Remove item from cart
  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  // Clear cart
  void clearCart() {
    _cartItems = [];
    notifyListeners();
  }

  // Search products
  Future<List<Product>> searchProducts(String query) async {
    if (query.isEmpty) return [];

    // Filter products based on the query
    return _products
        .where((product) =>
            product.name.toLowerCase().contains(query.toLowerCase()) ||
            product.description.toLowerCase().contains(query.toLowerCase()) ||
            product.category.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // Helper methods
  void _setLoading(bool value) {
    if (_isLoading == value) return; // Avoid unnecessary updates

    _isLoading = value;

    // Use addPostFrameCallback to ensure we're not notifying during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        notifyListeners();
      }
    });
  }

  void _clearError() {
    if (_error == null) return; // Avoid unnecessary updates

    _error = null;

    // Use addPostFrameCallback to ensure we're not notifying during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        notifyListeners();
      }
    });
  }

  void _setError(String error) {
    if (_error == error) return; // Avoid unnecessary updates

    _error = error;

    // Use addPostFrameCallback to ensure we're not notifying during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        notifyListeners();
      }
    });
  }

  // Add a property to track if the provider is mounted
  bool _mounted = true;
  bool get mounted => _mounted;

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  // Fetch all products
  Future<void> fetchProducts() async {
    _setLoading(true);
    _clearError();

    try {
      final products = await _productService.getProducts();
      _products = products;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Fetch featured products
  Future<void> fetchFeaturedProducts() async {
    try {
      final products = await _productService.getRandomProducts(8);
      _featuredProducts = products;
      notifyListeners();
    } catch (e) {
      print('Error fetching featured products: $e');
    }
  }

  // Fetch recommended products
  Future<void> fetchRecommendedProducts() async {
    try {
      final products = await _productService.getRandomProducts(6);
      _recommendedProducts = products;
      notifyListeners();
    } catch (e) {
      print('Error fetching recommended products: $e');
    }
  }

  // Find a product by its ID
  Product? findProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      // If the product is not found, return null
      return null;
    }
  }

  Future<bool> addProduct(Product product, {XFile? imageFile}) async {
    try {
      // Convert the Product object to a Map of strings for the multipart request
      final productData = {
        'name': product.name,
        'description': product.description,
        'price': product.price.toString(),
        'category': product.category,
        'stockQuantity': product.stockQuantity.toString(),
        'weight': product.weight.toString(),
        'expiryDate': product.expiryDate.toIso8601String(),
        'temperatureRequirement[minTemperature]':
            product.temperatureRequirement.minTemperature.toString(),
        'temperatureRequirement[maxTemperature]':
            product.temperatureRequirement.maxTemperature.toString(),
        'temperatureRequirement[zone]':
            product.temperatureRequirement.zone.name,
      };

      print('Adding product with data: $productData');
      print('Image file: ${imageFile?.path}');

      // Pass both the data and the image file to the ApiService
      final response =
          await ApiService.createProduct(productData, imageFile: imageFile);

      print('API Response: $response');

      if (response['success'] == true) {
        final newProduct = Product.fromJson(response['data']);
        _products.add(newProduct);
        notifyListeners();
        print('Product added successfully to local list');
        return true;
      } else {
        _error = response['message'] ?? 'Unknown error occurred';
        print('API Error: $_error');
        return false;
      }
    } catch (e) {
      _error = 'Network error: ${e.toString()}';
      print('Exception in addProduct: $e');
      return false;
    }
  }

  // Update existing product
  Future<void> updateProduct(Product product) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedProduct = await _productService.updateProduct(product);

      // Update in the products list
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index >= 0) {
        _products[index] = updatedProduct;
      }

      // Also update in other lists if present
      final featuredIndex =
          _featuredProducts.indexWhere((p) => p.id == product.id);
      if (featuredIndex >= 0) {
        _featuredProducts[featuredIndex] = updatedProduct;
      }

      final recommendedIndex =
          _recommendedProducts.indexWhere((p) => p.id == product.id);
      if (recommendedIndex >= 0) {
        _recommendedProducts[recommendedIndex] = updatedProduct;
      }

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      throw e; // Re-throw to let the UI handle it
    }
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    _setLoading(true);
    _clearError();

    try {
      await _productService.deleteProduct(productId);

      // Remove from all lists
      _products.removeWhere((p) => p.id == productId);
      _featuredProducts.removeWhere((p) => p.id == productId);
      _recommendedProducts.removeWhere((p) => p.id == productId);

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      throw e; // Re-throw to let the UI handle it
    }
  }

  // Fetch products for a specific vendor
  Future<List<Product>> fetchVendorProducts(String vendorId) async {
    _setLoading(true);
    _clearError();

    try {
      final products = await _productService.getProductsByVendor(vendorId);

      // If these are not already in our main list, add them
      for (final product in products) {
        final existingIndex = _products.indexWhere((p) => p.id == product.id);
        if (existingIndex < 0) {
          _products.add(product);
        }
      }

      _setLoading(false);
      notifyListeners();
      return products;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return []; // Return empty list on error
    }
  }
}
