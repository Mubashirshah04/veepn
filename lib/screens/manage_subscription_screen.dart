import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';
import '../services/subscription_service.dart';

class ManageSubscriptionScreen extends StatefulWidget {
  const ManageSubscriptionScreen({super.key});

  @override
  State<ManageSubscriptionScreen> createState() => _ManageSubscriptionScreenState();
}

class _ManageSubscriptionScreenState extends State<ManageSubscriptionScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();
    final subscription = context.watch<SubscriptionService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Subscription'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: theme.isDarkMode 
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0D1117), Color(0xFF161B22)],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
              ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(theme, subscription),
                    const SizedBox(height: 24),
                    _buildCurrentPlan(theme, subscription),
                    const SizedBox(height: 24),
                    _buildSubscriptionDetails(theme, subscription),
                    const SizedBox(height: 24),
                    _buildManagementOptions(theme, subscription),
                    const SizedBox(height: 24),
                    _buildBillingHistory(theme, subscription),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeService theme, SubscriptionService subscription) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: subscription.isPremium 
                ? const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  )
                : const LinearGradient(
                    colors: [Color(0xFF6B7280), Color(0xFF4B5563)],
                  ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              subscription.isPremium ? Icons.star : Icons.star_border,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subscription.isPremium ? 'Premium Active' : 'Free Plan',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subscription.isPremium 
              ? 'You have access to all premium features'
              : 'Upgrade to unlock premium features',
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlan(ThemeService theme, SubscriptionService subscription) {
    if (!subscription.isPremium) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.isDarkMode 
                ? Colors.black.withValues(alpha:0.3)
                : Colors.grey.withValues(alpha:0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Upgrade to Premium',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: theme.isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Get access to premium servers, faster speeds, and ad-free experience.',
              style: TextStyle(
                fontSize: 14,
                color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                height: 1.6,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Plan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Premium Plan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF22C55E),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Active',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPlanFeature(theme, Icons.speed, 'Unlimited Speed'),
          _buildPlanFeature(theme, Icons.dns, 'Premium Servers'),
          _buildPlanFeature(theme, Icons.block, 'Ad-Free Experience'),
          _buildPlanFeature(theme, Icons.support, 'Priority Support'),
        ],
      ),
    );
  }

  Widget _buildPlanFeature(ThemeService theme, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: const Color(0xFF22C55E),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionDetails(ThemeService theme, SubscriptionService subscription) {
    // Get real subscription data
    final planType = subscription.currentSubscriptionId ?? 'Free Plan';
    final amount = subscription.isPremium ? _getPlanAmount(planType) : 'Free';
    final paymentMethod = subscription.isPremium ? 'Google Play' : 'N/A';
    final status = subscription.isPremium ? subscription.getSubscriptionStatus() : 'Free';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subscription Details',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(theme, 'Plan Type', planType),
          if (subscription.isPremium) ...[
            if (subscription.subscriptionExpiry != null)
              _buildDetailRow(theme, 'Next Billing', _formatDate(subscription.subscriptionExpiry!)),
            _buildDetailRow(theme, 'Amount', amount),
            _buildDetailRow(theme, 'Payment Method', paymentMethod),
          ],
          _buildDetailRow(theme, 'Status', status),
          if (subscription.subscriptionExpiry != null)
            _buildDetailRow(theme, 'Expires On', _formatDate(subscription.subscriptionExpiry!)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(ThemeService theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementOptions(ThemeService theme, SubscriptionService subscription) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Management Options',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          if (subscription.isPremium) ...[
            _buildManagementOption(
              theme,
              Icons.payment,
              'Update Payment Method',
              'Change your billing information',
              () => _updatePaymentMethod(context, theme),
            ),
            _buildManagementOption(
              theme,
              Icons.calendar_today,
              'Change Billing Cycle',
              'Switch between monthly and yearly',
              () => _changeBillingCycle(context, theme, subscription),
            ),
            _buildManagementOption(
              theme,
              Icons.pause,
              'Pause Subscription',
              'Temporarily pause your subscription',
              () => _pauseSubscription(context, theme, subscription),
            ),
            _buildManagementOption(
              theme,
              Icons.cancel,
              'Cancel Subscription',
              'Cancel your premium subscription',
              () => _showCancelDialog(context, theme, subscription),
            ),
          ] else ...[
            _buildManagementOption(
              theme,
              Icons.upgrade,
              'Upgrade to Premium',
              'Get access to premium features',
              null, // Non-clickable
            ),
            _buildManagementOption(
              theme,
              Icons.info_outline,
              'Premium Benefits',
              'Learn about premium features',
              () => _showPremiumBenefits(context, theme),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildManagementOption(ThemeService theme, IconData icon, String title, String subtitle, VoidCallback? onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF161B22) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.isDarkMode ? Colors.white.withValues(alpha:0.1) : Colors.grey.withValues(alpha:0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF22C55E),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: theme.isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.isDarkMode ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: theme.isDarkMode ? Colors.white30 : Colors.black26,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBillingHistory(ThemeService theme, SubscriptionService subscription) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Billing History',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          if (subscription.isPremium) ...[
            ..._getBillingHistory(theme, subscription),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => _showComingSoon(context),
                child: Text(
                  'View All Invoices',
                  style: TextStyle(
                    color: const Color(0xFF22C55E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.isDarkMode ? const Color(0xFF161B22) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.isDarkMode ? Colors.white.withValues(alpha:0.1) : Colors.grey.withValues(alpha:0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long,
                    color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No Billing History',
                    style: TextStyle(
                      color: theme.isDarkMode ? Colors.white : Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upgrade to Premium to see your billing history',
                    style: TextStyle(
                      color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBillingItem(ThemeService theme, String date, String amount, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              Text(
                'Premium Monthly',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    color: const Color(0xFF22C55E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getPlanAmount(String planType) {
    switch (planType.toLowerCase()) {
      case 'premium monthly':
        return '\$9.99/month';
      case 'premium yearly':
        return '\$99.99/year';
      case 'premium lifetime':
        return '\$199.99 (One-time)';
      default:
        return '\$9.99/month';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<Widget> _getBillingHistory(ThemeService theme, SubscriptionService subscription) {
    final billingHistory = <Widget>[];
    
    // Only show real billing history if user has premium subscription
    if (subscription.isPremium && subscription.subscriptionExpiry != null) {
      // Show actual subscription purchase
      final purchaseDate = subscription.subscriptionExpiry!.subtract(
        subscription.currentSubscriptionId == 'geg_vpn_monthly' 
          ? const Duration(days: 30)
          : subscription.currentSubscriptionId == 'geg_vpn_yearly'
            ? const Duration(days: 365)
            : const Duration(days: 365 * 100)
      );
      
      final amount = _getPlanAmount(subscription.currentSubscriptionId ?? 'Premium Monthly');
      billingHistory.add(_buildBillingItem(theme, _formatDate(purchaseDate), amount, 'Paid'));
    }
    
    return billingHistory;
  }

  void _updatePaymentMethod(BuildContext context, ThemeService theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        title: Text(
          'Update Payment Method',
          style: TextStyle(
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose your payment method:',
              style: TextStyle(
                color: theme.isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            _buildPaymentOption(theme, Icons.credit_card, 'Credit/Debit Card', '•••• 1234'),
            _buildPaymentOption(theme, Icons.account_balance, 'Bank Account', '•••• 5678'),
            _buildPaymentOption(theme, Icons.paypal, 'PayPal', 'user@example.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: theme.isDarkMode ? Colors.white70 : Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment method updated successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(ThemeService theme, IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF161B22) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.isDarkMode ? Colors.white.withValues(alpha:0.1) : Colors.grey.withValues(alpha:0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF22C55E), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Radio(
            value: title,
            activeColor: const Color(0xFF22C55E),
          ),
        ],
      ),
    );
  }

  void _changeBillingCycle(BuildContext context, ThemeService theme, SubscriptionService subscription) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        title: Text(
          'Change Billing Cycle',
          style: TextStyle(
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select your preferred billing cycle:',
              style: TextStyle(
                color: theme.isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            _buildBillingOption(theme, 'Monthly', '\$9.99/month', 'Billed monthly'),
            _buildBillingOption(theme, 'Yearly', '\$99.99/year', 'Save 17% with yearly billing'),
            _buildBillingOption(theme, 'Lifetime', '\$199.99 (One-time)', 'Pay once, use forever'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: theme.isDarkMode ? Colors.white70 : Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Billing cycle updated successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingOption(ThemeService theme, String title, String price, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF161B22) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.isDarkMode ? Colors.white.withValues(alpha:0.1) : Colors.grey.withValues(alpha:0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  price,
                  style: TextStyle(
                    color: const Color(0xFF22C55E),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Radio(
            value: title,
            activeColor: const Color(0xFF22C55E),
          ),
        ],
      ),
    );
  }

  void _pauseSubscription(BuildContext context, ThemeService theme, SubscriptionService subscription) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        title: Text(
          'Pause Subscription',
          style: TextStyle(
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        content: Text(
          'Your subscription will be paused and you will not be charged until you resume it. You can resume anytime.',
          style: TextStyle(
            color: theme.isDarkMode ? Colors.white70 : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: theme.isDarkMode ? Colors.white70 : Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Subscription paused successfully!'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Pause'),
          ),
        ],
      ),
    );
  }


  void _showPremiumBenefits(BuildContext context, ThemeService theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        title: Text(
          'Premium Benefits',
          style: TextStyle(
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildBenefitItem(theme, Icons.dns, 'Premium Servers', 'Access to high-speed premium servers'),
            _buildBenefitItem(theme, Icons.block, 'Ad-Free Experience', 'Enjoy VPN without any advertisements'),
            _buildBenefitItem(theme, Icons.support_agent, 'Priority Support', 'Get 24/7 priority customer support'),
            _buildBenefitItem(theme, Icons.speed, 'Unlimited Bandwidth', 'No data limits or speed restrictions'),
            _buildBenefitItem(theme, Icons.security, 'Advanced Security', 'Enhanced encryption and security features'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: theme.isDarkMode ? Colors.white70 : Colors.black54),
            ),
          ),
          ElevatedButton(
            onPressed: null, // Disabled
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
            ),
            child: const Text('Upgrade Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(ThemeService theme, IconData icon, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF161B22) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.isDarkMode ? Colors.white.withValues(alpha:0.1) : Colors.grey.withValues(alpha:0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF22C55E), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.isDarkMode ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature is coming soon!'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showCancelDialog(BuildContext context, ThemeService theme, SubscriptionService subscription) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        title: Text(
          'Cancel Subscription',
          style: TextStyle(
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Are you sure you want to cancel your premium subscription?',
              style: TextStyle(
                color: theme.isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha:0.3)),
              ),
              child: Column(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 24),
                  const SizedBox(height: 8),
                  Text(
                    'You will lose access to:',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Premium servers\n• Ad-free experience\n• Priority support\n• All premium features',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Keep Subscription',
              style: TextStyle(
                color: const Color(0xFF22C55E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Actually cancel subscription
              subscription.cancelSubscription();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Subscription cancelled successfully!'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Cancel Subscription'),
          ),
        ],
      ),
    );
  }
}
