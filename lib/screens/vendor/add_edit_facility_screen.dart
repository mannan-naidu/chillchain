import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../constants/app_constants.dart';
import '../../models/storage.dart';
import '../../providers/storage_provider.dart';
import '../../utils/currency_utils.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class AddEditFacilityScreen extends StatefulWidget {
  final StorageFacility? facility;

  const AddEditFacilityScreen({
    Key? key,
    this.facility,
  }) : super(key: key);

  @override
  State<AddEditFacilityScreen> createState() => _AddEditFacilityScreenState();
}

class _AddEditFacilityScreenState extends State<AddEditFacilityScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _streetAddressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _totalCapacityController = TextEditingController();
  final _availableCapacityController = TextEditingController();

  // Rate controllers
  final _frozenHourlyController = TextEditingController();
  final _chilledHourlyController = TextEditingController();
  final _coolHourlyController = TextEditingController();
  final _ambientHourlyController = TextEditingController();

  final _frozenDailyController = TextEditingController();
  final _chilledDailyController = TextEditingController();
  final _coolDailyController = TextEditingController();
  final _ambientDailyController = TextEditingController();

  final _frozenMonthlyController = TextEditingController();
  final _chilledMonthlyController = TextEditingController();
  final _coolMonthlyController = TextEditingController();
  final _ambientMonthlyController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  XFile? _imageFile;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();

    if (widget.facility != null) {
      // Editing existing facility
      _nameController.text = widget.facility!.name;
      _descriptionController.text = widget.facility!.description ?? '';
      _contactPhoneController.text = widget.facility!.contactPhone;
      _licenseNumberController.text = widget.facility!.licenseNumber;
      _streetAddressController.text = widget.facility!.address.streetAddress;
      _cityController.text = widget.facility!.address.city;
      _stateController.text = widget.facility!.address.state;
      _postalCodeController.text = widget.facility!.address.postalCode;
      _countryController.text = widget.facility!.address.country;
      _latitudeController.text = widget.facility!.address.latitude.toString();
      _longitudeController.text = widget.facility!.address.longitude.toString();
      _totalCapacityController.text = widget.facility!.totalCapacity.toString();
      _availableCapacityController.text =
          widget.facility!.availableCapacity.toString();

      // Set rates
      _frozenHourlyController.text =
          widget.facility!.hourlyRates['frozen']?.toString() ?? '';
      _chilledHourlyController.text =
          widget.facility!.hourlyRates['chilled']?.toString() ?? '';
      _coolHourlyController.text =
          widget.facility!.hourlyRates['cool']?.toString() ?? '';
      _ambientHourlyController.text =
          widget.facility!.hourlyRates['ambient']?.toString() ?? '';

      _frozenDailyController.text =
          widget.facility!.dailyRates['frozen']?.toString() ?? '';
      _chilledDailyController.text =
          widget.facility!.dailyRates['chilled']?.toString() ?? '';
      _coolDailyController.text =
          widget.facility!.dailyRates['cool']?.toString() ?? '';
      _ambientDailyController.text =
          widget.facility!.dailyRates['ambient']?.toString() ?? '';

      _frozenMonthlyController.text =
          widget.facility!.monthlyRates['frozen']?.toString() ?? '';
      _chilledMonthlyController.text =
          widget.facility!.monthlyRates['chilled']?.toString() ?? '';
      _coolMonthlyController.text =
          widget.facility!.monthlyRates['cool']?.toString() ?? '';
      _ambientMonthlyController.text =
          widget.facility!.monthlyRates['ambient']?.toString() ?? '';
    } else {
      // New facility - set defaults
      _countryController.text = 'USA';
      _totalCapacityController.text = '1000';
      _availableCapacityController.text = '1000';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _contactPhoneController.dispose();
    _licenseNumberController.dispose();
    _streetAddressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _totalCapacityController.dispose();
    _availableCapacityController.dispose();

    _frozenHourlyController.dispose();
    _chilledHourlyController.dispose();
    _coolHourlyController.dispose();
    _ambientHourlyController.dispose();
    _frozenDailyController.dispose();
    _chilledDailyController.dispose();
    _coolDailyController.dispose();
    _ambientDailyController.dispose();
    _frozenMonthlyController.dispose();
    _chilledMonthlyController.dispose();
    _coolMonthlyController.dispose();
    _ambientMonthlyController.dispose();

    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() {
          _imageFile = image;
          // For web, we need to read the image as bytes
          if (kIsWeb) {
            image.readAsBytes().then((bytes) {
              setState(() {
                _imageBytes = bytes;
              });
            });
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _saveFacility() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final facilityData = {
        'name': _nameController.text,
        'description': _descriptionController.text,
        'contactPhone': _contactPhoneController.text,
        'licenseNumber': _licenseNumberController.text,
        'address': {
          'streetAddress': _streetAddressController.text,
          'city': _cityController.text,
          'state': _stateController.text,
          'postalCode': _postalCodeController.text,
          'country': _countryController.text,
          'coordinates': {
            'latitude': double.parse(_latitudeController.text),
            'longitude': double.parse(_longitudeController.text),
          }
        },
        'totalCapacity': int.parse(_totalCapacityController.text),
        'availableCapacity': int.parse(_availableCapacityController.text),
        'hourlyRates': {
          'frozen': double.tryParse(_frozenHourlyController.text) ?? 0.0,
          'chilled': double.tryParse(_chilledHourlyController.text) ?? 0.0,
          'cool': double.tryParse(_coolHourlyController.text) ?? 0.0,
          'ambient': double.tryParse(_ambientHourlyController.text) ?? 0.0,
        },
        'dailyRates': {
          'frozen': double.tryParse(_frozenDailyController.text) ?? 0.0,
          'chilled': double.tryParse(_chilledDailyController.text) ?? 0.0,
          'cool': double.tryParse(_coolDailyController.text) ?? 0.0,
          'ambient': double.tryParse(_ambientDailyController.text) ?? 0.0,
        },
        'monthlyRates': {
          'frozen': double.tryParse(_frozenMonthlyController.text) ?? 0.0,
          'chilled': double.tryParse(_chilledMonthlyController.text) ?? 0.0,
          'cool': double.tryParse(_coolMonthlyController.text) ?? 0.0,
          'ambient': double.tryParse(_ambientMonthlyController.text) ?? 0.0,
        },
      };

      if (widget.facility == null) {
        // Create new facility
        final response = await ApiService.createFacility(facilityData,
            imageFile: _imageFile);

        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Facility created successfully! Waiting for admin approval.')),
          );
          Navigator.pop(context, true);
        } else {
          setState(() {
            _errorMessage = response['message'] ?? 'Failed to create facility';
          });
        }
      } else {
        // Update existing facility
        final response =
            await ApiService.updateFacility(widget.facility!.id, facilityData);

        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Facility updated successfully!')),
          );
          Navigator.pop(context, true);
        } else {
          setState(() {
            _errorMessage = response['message'] ?? 'Failed to update facility';
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error saving facility: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.facility == null ? 'Add Facility' : 'Edit Facility'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveFacility,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade300),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                      ),

                    // Image Section
                    _buildImageSection(),

                    const SizedBox(height: 24),

                    // Basic Information
                    _buildSectionTitle('Basic Information'),
                    _buildTextField(_nameController, 'Facility Name',
                        'Enter facility name', true),
                    _buildTextField(_descriptionController, 'Description',
                        'Enter facility description', false,
                        maxLines: 3),
                    _buildTextField(_contactPhoneController, 'Contact Phone',
                        '+1234567890', true),
                    _buildTextField(_licenseNumberController, 'License Number',
                        'Enter license number', true),

                    const SizedBox(height: 24),

                    // Address Information
                    _buildSectionTitle('Address Information'),
                    _buildTextField(_streetAddressController, 'Street Address',
                        '123 Main St', true),
                    Row(
                      children: [
                        Expanded(
                            child: _buildTextField(
                                _cityController, 'City', 'New York', true)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildTextField(
                                _stateController, 'State', 'NY', true)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: _buildTextField(_postalCodeController,
                                'Postal Code', '10001', true)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildTextField(
                                _countryController, 'Country', 'USA', true)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: _buildTextField(_latitudeController,
                                'Latitude', '40.7128', true)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildTextField(_longitudeController,
                                'Longitude', '-74.0060', true)),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Capacity Information
                    _buildSectionTitle('Capacity Information'),
                    Row(
                      children: [
                        Expanded(
                            child: _buildTextField(_totalCapacityController,
                                'Total Capacity (cubic meters)', '1000', true)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildTextField(
                                _availableCapacityController,
                                'Available Capacity (cubic meters)',
                                '1000',
                                true)),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Pricing Information
                    _buildSectionTitle('Pricing Information'),
                    _buildPricingSection(),

                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveFacility,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : Text(
                                widget.facility == null
                                    ? 'Create Facility'
                                    : 'Update Facility',
                                style: const TextStyle(
                                    fontSize: 16, color: Colors.white),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Info about verification
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Your facility will be reviewed by an admin before it becomes visible to customers.',
                              style: TextStyle(color: Colors.blue.shade700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Facility Image',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 200,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: _imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb && _imageBytes != null
                              ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                              : Image.file(
                                  File(_imageFile!.path),
                                  fit: BoxFit.cover,
                                ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate,
                                size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to add image',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      String hint, bool isRequired,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label + (isRequired ? ' *' : ''),
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        maxLines: maxLines,
        validator: isRequired
            ? (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter $label';
                }
                return null;
              }
            : null,
      ),
    );
  }

  Widget _buildPricingSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPricingRow('Frozen', _frozenHourlyController,
                _frozenDailyController, _frozenMonthlyController),
            _buildPricingRow('Chilled', _chilledHourlyController,
                _chilledDailyController, _chilledMonthlyController),
            _buildPricingRow('Cool', _coolHourlyController,
                _coolDailyController, _coolMonthlyController),
            _buildPricingRow('Ambient', _ambientHourlyController,
                _ambientDailyController, _ambientMonthlyController),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingRow(String zone, TextEditingController hourly,
      TextEditingController daily, TextEditingController monthly) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              zone,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: hourly,
              decoration: InputDecoration(
                labelText: 'Hourly',
                border: const OutlineInputBorder(),
                isDense: true,
                prefixText: '${CurrencyUtils.symbol} ',
              ),
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: daily,
              decoration: InputDecoration(
                labelText: 'Daily',
                border: const OutlineInputBorder(),
                isDense: true,
                prefixText: '${CurrencyUtils.symbol} ',
              ),
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: monthly,
              decoration: InputDecoration(
                labelText: 'Monthly',
                border: const OutlineInputBorder(),
                isDense: true,
                prefixText: '${CurrencyUtils.symbol} ',
              ),
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      ),
    );
  }
}
