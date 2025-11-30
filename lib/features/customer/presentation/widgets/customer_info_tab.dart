import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../customer/domain/entities/customer.dart';

class CustomerInfoTab extends StatelessWidget {
  final Customer customer;

  const CustomerInfoTab({super.key, required this.customer});

  Future<void> _launchWhatsApp() async {
    final phone = customer.whatsappNumber ?? customer.phone;
    final url = Uri.parse(
      'https://wa.me/${phone.replaceAll(RegExp(r'[^\d+]'), '')}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchPhone() async {
    final url = Uri.parse('tel:${customer.phone}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _launchEmail() async {
    if (customer.email == null) return;
    final url = Uri.parse('mailto:${customer.email}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Contact Actions
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _launchPhone,
                icon: const Icon(Icons.phone),
                label: const Text('Call'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _launchWhatsApp,
                icon: const Icon(Icons.chat),
                label: const Text('WhatsApp'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
          ],
        ),
        if (customer.email != null) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _launchEmail,
            icon: const Icon(Icons.email),
            label: const Text('Send Email'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
        const SizedBox(height: 24),

        // Customer Info
        _buildInfoCard('Contact Information', [
          _buildInfoRow(Icons.phone, 'Phone', customer.phone),
          if (customer.whatsappNumber != null)
            _buildInfoRow(Icons.chat, 'WhatsApp', customer.whatsappNumber!),
          if (customer.email != null)
            _buildInfoRow(Icons.email, 'Email', customer.email!),
        ]),
        const SizedBox(height: 16),

        if (customer.address != null || customer.state != null) ...[
          _buildInfoCard('Address', [
            if (customer.address != null)
              _buildInfoRow(Icons.location_on, 'Address', customer.address!),
            if (customer.state != null)
              _buildInfoRow(Icons.map, 'State', customer.state!),
            if (customer.country != null)
              _buildInfoRow(Icons.flag, 'Country', customer.country!),
          ]),
          const SizedBox(height: 16),
        ],

        _buildInfoCard('Financial Summary', [
          _buildInfoRow(
            Icons.account_balance_wallet,
            'Total Spent',
            '₦${customer.totalSpent.toStringAsFixed(2)}',
          ),
          _buildInfoRow(
            Icons.payment,
            'Current Balance',
            '₦${customer.currentBalance.toStringAsFixed(2)}',
            valueColor: customer.currentBalance > 0 ? Colors.red : Colors.green,
          ),
        ]),

        if (customer.notes != null && customer.notes!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildInfoCard('Notes', [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(customer.notes!),
            ),
          ]),
        ],
      ],
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
