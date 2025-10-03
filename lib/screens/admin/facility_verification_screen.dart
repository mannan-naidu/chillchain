import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../constants/app_constants.dart';
import '../../models/storage.dart';
import '../../models/user.dart';
import '../../providers/storage_provider.dart';
import 'facility_verification_detail_screen.dart';

class FacilityVerificationScreen extends StatefulWidget {
  const FacilityVerificationScreen({Key? key}) : super(key: key);

  @override
  _FacilityVerificationScreenState createState() =>
      _FacilityVerificationScreenState();
}

class _FacilityVerificationScreenState extends State<FacilityVerificationScreen>
    with TickerProviderStateMixin {
  bool _isLoading = true;
  List<StorageFacility> _pendingFacilities = [];
  List<StorageFacility> _approvedFacilities = [];
  List<StorageFacility> _rejectedFacilities = [];
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFacilities();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFacilities() async {
    setState(() => _isLoading = true);

    try {
      final storageProvider =
          Provider.of<StorageProvider>(context, listen: false);

      // Load all facilities from the provider
      await storageProvider.fetchAllFacilities();

      // Get all facilities and categorize them
      final allFacilities = storageProvider.facilities;

      print('Loaded ${allFacilities.length} facilities from API');
      print('Pending: ${allFacilities.where((f) => !f.isVerified).length}');
      print('Approved: ${allFacilities.where((f) => f.isVerified).length}');

      setState(() {
        _pendingFacilities = allFacilities.where((f) => !f.isVerified).toList();
        _approvedFacilities = allFacilities.where((f) => f.isVerified).toList();
        _rejectedFacilities = []; // No rejected facilities for now
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading facilities: $e');
      setState(() => _isLoading = false);
    }
  }

  // Mock data methods removed - now using real data from StorageProvider

  Future<void> _approveFacility(StorageFacility facility) async {
    try {
      final storageProvider =
          Provider.of<StorageProvider>(context, listen: false);

      // Call the API to verify the facility
      final result = await storageProvider.verifyFacility(facility.id);

      if (result) {
        // Reload facilities to get updated data
        await _loadFacilities();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${facility.name} has been approved')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to approve ${facility.name}')),
        );
      }
    } catch (e) {
      print('Error approving facility: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error approving facility: $e')),
      );
    }
  }

  Future<void> _rejectFacility(StorageFacility facility, String reason) async {
    try {
      // For now, just remove from pending list
      // In a real app, you might want to add a rejection reason field to the database
      setState(() {
        _pendingFacilities.removeWhere((f) => f.id == facility.id);
        _rejectedFacilities.add(facility);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${facility.name} has been rejected: $reason')),
      );
    } catch (e) {
      print('Error rejecting facility: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error rejecting facility: $e')),
      );
    }
  }

  void _showRejectionDialog(StorageFacility facility) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Facility'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please provide a rejection reason')),
                );
                return;
              }

              Navigator.pop(context);
              _rejectFacility(facility, reasonController.text.trim());
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _viewFacilityDetails(StorageFacility facility) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FacilityVerificationDetailScreen(facility: facility),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: AppConstants.primaryColor,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPendingList(),
              _buildApprovedList(),
              _buildRejectedList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPendingList() {
    if (_pendingFacilities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No pending verification requests',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFacilities,
      child: ListView.builder(
        itemCount: _pendingFacilities.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final facility = _pendingFacilities[index];
          return _buildFacilityCard(
            facility,
            isPending: true,
          );
        },
      ),
    );
  }

  Widget _buildApprovedList() {
    if (_approvedFacilities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No approved facilities',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFacilities,
      child: ListView.builder(
        itemCount: _approvedFacilities.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final facility = _approvedFacilities[index];
          return _buildFacilityCard(
            facility,
            isApproved: true,
          );
        },
      ),
    );
  }

  Widget _buildRejectedList() {
    if (_rejectedFacilities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No rejected facilities',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFacilities,
      child: ListView.builder(
        itemCount: _rejectedFacilities.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final facility = _rejectedFacilities[index];
          return _buildFacilityCard(
            facility,
            isRejected: true,
          );
        },
      ),
    );
  }

  Widget _buildFacilityCard(
    StorageFacility facility, {
    bool isPending = false,
    bool isApproved = false,
    bool isRejected = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: isPending
                  ? Colors.orange
                  : isApproved
                      ? Colors.green
                      : Colors.red,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isPending
                      ? Icons.pending
                      : isApproved
                          ? Icons.verified
                          : Icons.cancel,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  isPending
                      ? 'Pending Verification'
                      : isApproved
                          ? 'Approved'
                          : 'Rejected',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (isPending)
                  Text(
                    'Submitted: ${DateFormat('MMM d, yyyy').format(DateTime.now().subtract(const Duration(days: 3)))}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),

          // Facility details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Facility icon or placeholder
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.warehouse,
                        size: 32,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            facility.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            facility.address.fullAddress,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.phone,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                facility.contactPhone,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // License info
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.description,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'License Number:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            facility.licenseNumber,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // View details button
                    OutlinedButton.icon(
                      icon: const Icon(Icons.visibility),
                      label: const Text('View Details'),
                      onPressed: () => _viewFacilityDetails(facility),
                    ),
                    const SizedBox(width: 8),

                    // Approval/rejection buttons for pending facilities
                    if (isPending) ...[
                      ElevatedButton.icon(
                        icon: const Icon(Icons.cancel),
                        label: const Text('Reject'),
                        onPressed: () => _showRejectionDialog(facility),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Approve'),
                        onPressed: () => _approveFacility(facility),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
