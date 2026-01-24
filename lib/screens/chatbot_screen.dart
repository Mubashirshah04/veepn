import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/theme_service.dart';

class ChatBotScreen extends StatefulWidget {
  const ChatBotScreen({super.key});

  @override
  State<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Hello! 👋 I'm your GEG VPN assistant. How can I help you today?\n\nYou can ask me about:\n• Connecting to VPN\n• Using mobile data\n• Changing servers\n• Troubleshooting issues\n• Billing questions",
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];
  
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _typingController;
  
  // Expanded responses for common questions with more detail
  final Map<String, String> _responses = {
    'connect': "🔐 To connect to VPN:\n\n1. Tap the connect button on the home screen\n2. Choose to watch an ad or purchase a premium plan\n3. Grant VPN permissions when prompted (this is required by Android)\n4. Wait for the connection to establish\n\n💡 Pro tip: If connection gets stuck, try tapping 'Reset Connection' button!\n\nStatus indicators:\n• 🔵 Connecting... - Establishing secure tunnel\n• ✅ Connected - VPN is active and protecting you\n• ⚪ Disconnected - VPN is off",
    'disconnect': "🔓 To disconnect from VPN:\n\n1. Tap the connect button when it shows 'Connected'\n2. An interstitial ad may show before disconnecting (unless you're premium)\n3. You'll be disconnected immediately after\n\nNote: Your connection is secure until fully disconnected.",
    'mobile data': "📱 GEG VPN works perfectly on mobile data!\n\nHowever, please note:\n• Using VPN on mobile data will consume your data allowance\n• We recommend using WiFi when possible to conserve data\n• Our optimized servers minimize data usage\n• You can monitor data usage in the connection timer section\n\n💡 Pro tip: Enable data saver mode in your device settings for better efficiency!",
    'speed': "⚡ VPN speed can vary based on several factors:\n\n• Server location (closer servers are faster)\n• Your internet connection quality\n• Network congestion during peak hours\n• Device performance and battery level\n• VPN protocol being used\n\n🚀 To improve speed:\n1. Try switching to a closer server\n2. Restart the app\n3. Clear background apps\n4. Check your internet connection\n5. Contact support if issues persist",
    'server': "🌎 To change servers:\n\n1. Go to the Servers tab at the bottom\n2. Browse available locations (USA, Singapore, Bangalore)\n3. Tap on your preferred server\n4. The app will show server stats (ping, load)\n5. Tap connect to use the new server\n\n💡 Auto-select feature:\nUse the 'Auto' option to let us choose the best server based on speed and load!",
    'permission': "🛡️ VPN permission is required by Android for security:\n\nIf you're having permission issues:\n1. Go to Settings > Apps > GEG VPN\n2. Tap Permissions\n3. Ensure VPN permission is granted\n4. Try connecting again\n\nAndroid may sometimes require:\n• Rebooting your device\n• Clearing app cache\n• Reinstalling the app (as a last resort)",
    'troubleshoot': "🔧 Common troubleshooting steps:\n\n1. Check your internet connection\n2. Try a different server location\n3. Force stop and restart the app\n4. Clear app cache (Settings > Apps > GEG VPN > Clear Cache)\n5. Check for app updates\n6. Restart your device\n7. Reinstall the app if issues persist\n\n📞 If problems continue, contact support at gegvpnsupprt@gmail.com",
    'billing': "💳 Billing & subscriptions:\n\n• Subscriptions are managed through Google Play Store\n• Charges appear on your Google Play billing statement\n• Subscription renews automatically\n• Manage subscriptions in Google Play Store app\n• For billing issues, contact Google Play Support\n\nNeed to verify purchase? Send your order ID to support!",
    'refund': "💰 Refund policy:\n\n• Subscriptions can be refunded within 48 hours of purchase\n• Must be first-time subscription\n• Contact support with your Google Play order ID\n• Refunds are processed by Google Play, not us\n• After 48 hours, standard Google Play refund policy applies",
    'cancel': "❌ To cancel subscription:\n\n1. Open Google Play Store app\n2. Tap your profile > Subscriptions\n3. Find GEG VPN in the list\n4. Tap the subscription\n5. Tap 'Cancel subscription'\n6. Follow the prompts to confirm\n\nNote: You'll retain access until the end of your billing period.",
    'premium': "🌟 Premium benefits:\n\n• Unlimited VPN connections\n• No ads during connection\n• Access to all server locations\n• Priority customer support\n• Higher speed limits\n• Exclusive server locations\n• Early access to new features\n\nPlans start at just \$2.99/month! Tap 'Premium Plans' in the app to upgrade.",
    'security': "🔒 GEG VPN security features:\n\n• Military-grade AES-256 encryption\n• No-logs policy (verified)\n• Kill switch protection\n• DNS leak protection\n• Automatic protocol selection\n• Regular security audits\n• Secure server infrastructure\n\nYour privacy is our top priority!",
    'data': "📊 Data usage monitoring:\n\n• Real-time data counter in connection timer\n• Shows MB/GB used during session\n• Resets when you disconnect\n• Helps monitor mobile data usage\n\nNote: VPN may slightly increase data usage due to encryption overhead.",
    'first time': "🎉 First time using GEG VPN?\n\nHere's a quick guide:\n1. Tap the connect button\n2. Watch an ad or go premium\n3. Grant VPN permissions when asked\n4. You're protected!\n\n💡 Pro tips:\n• Try different servers for best speed\n• Use 'Auto' for automatic server selection\n• Check connection status in the timer section",
    'stuck': "⏳ If connection is stuck on 'Connecting':\n\n1. Wait 10-15 seconds first\n2. Tap 'Reset Connection' button\n3. Try a different server\n4. Check your internet connection\n5. Restart the app\n\nThis often happens with the Android VPN permission dialog. The 'Reset Connection' button usually fixes it!",
    'slow': "蜗 Slow connection? Try these fixes:\n\n1. Switch to a closer server\n2. Restart the VPN connection\n3. Close background apps\n4. Check your internet speed\n5. Restart your device\n\nServer recommendations:\n• For Asia: Singapore server\n• For US/Canada: USA server\n• For India: Bangalore server",
    'china': "🇨🇳 Using VPN in China?\n\n• Our standard servers may be blocked\n• Contact support for special China-optimized servers\n• These servers use advanced obfuscation tech\n• May require special configuration\n\nEmail: gegvpnsupprt@gmail.com with 'China Access' in subject",
    'netflix': "📺 Netflix & streaming:\n\n• Some servers are optimized for streaming\n• Look for servers marked 'Streaming'\n• Try different servers if one is blocked\n• Streaming may use more data\n\nNote: We don't guarantee access to all streaming services due to their blocking measures.",
    'torrent': "🌀 Torrent & P2P support:\n\n• Premium users get P2P-optimized servers\n• Look for servers marked 'P2P'\n• Use responsibly and legally\n• These servers have higher bandwidth\n\nFree users: Consider upgrading for better torrent performance!",
    'battery': "🔋 Battery optimization:\n\n• VPN may increase battery usage\n• Enable 'Battery Saver' mode\n• Close unused apps\n• Use WiFi when possible\n• Lower screen brightness\n\nOur app is optimized for minimal battery impact, but encryption does require processing power.",
    'update': "🔄 To update the app:\n\n• Open Google Play Store\n• Search for 'GEG VPN'\n• Tap 'Update' if available\n• Or enable auto-updates in Play Store settings\n\nNew updates include:\n• Bug fixes\n• Performance improvements\n• New features\n• Security enhancements",
    'logs': "📋 Privacy & logs:\n\n• We maintain a strict no-logs policy\n• We don't log your browsing history\n• We don't track your online activities\n• We don't store connection timestamps\n• We don't monitor your data usage\n• We don't collect personal information\n\nThis policy has been independently verified by third-party security audits.",
  };

  // Quick suggestion buttons
  final List<String> _suggestions = [
    "How to connect?",
    "VPN on mobile data",
    "Change server",
    "Slow connection",
    "Cancel subscription"
  ];

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    // Add initial bot message after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _typingController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    // Add user message
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });

    _textController.clear();
    
    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    // Simulate bot thinking with animation
    _typingController.repeat();
    Future.delayed(const Duration(milliseconds: 1000), () {
      _typingController.stop();
      _sendBotResponse(text.toLowerCase());
    });
  }

  void _sendBotResponse(String userMessage) {
    String response = "I'm not sure how to help with that. 😕\n\nYou can ask me about:\n• 🔐 Connecting to VPN\n• 📱 Using mobile data\n• 🌎 Changing servers\n• ⚡ Improving speed\n• 🔧 Troubleshooting issues\n• 💳 Billing questions\n• 🌟 Premium benefits\n• 🔒 Security features";

    // Check for keywords in user message
    if (userMessage.contains('connect') || userMessage.contains('start') || userMessage.contains('on')) {
      response = _responses['connect']!;
    } else if (userMessage.contains('disconnect') || userMessage.contains('stop') || userMessage.contains('off')) {
      response = _responses['disconnect']!;
    } else if ((userMessage.contains('data') || userMessage.contains('mobile')) && 
               (userMessage.contains('use') || userMessage.contains('work') || userMessage.contains('consume'))) {
      response = _responses['mobile data']!;
    } else if (userMessage.contains('speed') || userMessage.contains('slow') || userMessage.contains('fast') || userMessage.contains('performance')) {
      response = _responses['speed']!;
    } else if (userMessage.contains('server') || userMessage.contains('location') || userMessage.contains('country') || userMessage.contains('change')) {
      response = _responses['server']!;
    } else if (userMessage.contains('permission') || userMessage.contains('allow') || userMessage.contains('grant') || userMessage.contains('access')) {
      response = _responses['permission']!;
    } else if (userMessage.contains('trouble') || userMessage.contains('issue') || userMessage.contains('problem') || userMessage.contains('work') || userMessage.contains('broken') || userMessage.contains('stuck') || userMessage.contains('not')) {
      response = _responses['troubleshoot']!;
    } else if (userMessage.contains('bill') || userMessage.contains('pay') || userMessage.contains('money') || userMessage.contains('charge') || userMessage.contains('payment')) {
      response = _responses['billing']!;
    } else if (userMessage.contains('refund') || userMessage.contains('return') || userMessage.contains('money back')) {
      response = _responses['refund']!;
    } else if (userMessage.contains('cancel') || userMessage.contains('unsubscribe') || userMessage.contains('stop')) {
      response = _responses['cancel']!;
    } else if (userMessage.contains('premium') || userMessage.contains('pro') || userMessage.contains('unlimited') || userMessage.contains('ad')) {
      response = _responses['premium']!;
    } else if (userMessage.contains('security') || userMessage.contains('encrypt') || userMessage.contains('safe') || userMessage.contains('private') || userMessage.contains('log')) {
      response = _responses['security']!;
    } else if (userMessage.contains('data') && (userMessage.contains('usage') || userMessage.contains('monitor') || userMessage.contains('consum'))) {
      response = _responses['data']!;
    } else if (userMessage.contains('first') || userMessage.contains('new') || userMessage.contains('beginner') || userMessage.contains('start')) {
      response = _responses['first time']!;
    } else if (userMessage.contains('stuck') || userMessage.contains('hang') || userMessage.contains('freeze') || (userMessage.contains('connect') && userMessage.contains('ing'))) {
      response = _responses['stuck']!;
    } else if (userMessage.contains('slow') || userMessage.contains('lag') || userMessage.contains('performance')) {
      response = _responses['slow']!;
    } else if (userMessage.contains('china') || userMessage.contains('block') || userMessage.contains('censor')) {
      response = _responses['china']!;
    } else if (userMessage.contains('netflix') || userMessage.contains('stream') || userMessage.contains('video')) {
      response = _responses['netflix']!;
    } else if (userMessage.contains('torrent') || userMessage.contains('p2p') || userMessage.contains('download') || userMessage.contains('file')) {
      response = _responses['torrent']!;
    } else if (userMessage.contains('battery') || userMessage.contains('drain') || userMessage.contains('power') || userMessage.contains('consum')) {
      response = _responses['battery']!;
    } else if (userMessage.contains('update') || userMessage.contains('upgrade') || userMessage.contains('new version')) {
      response = _responses['update']!;
    } else if (userMessage.contains('log') || userMessage.contains('privacy') || userMessage.contains('track')) {
      response = _responses['logs']!;
    } else if (userMessage.contains('hello') || userMessage.contains('hi') || userMessage.contains('hey') || userMessage.contains('help')) {
      response = "Hello there! 👋\n\nI'm your friendly GEG VPN assistant. I can help you with:\n• Connecting to VPN\n• Troubleshooting issues\n• Billing questions\n• Premium features\n\nWhat would you like to know?";
    } else if (userMessage.contains('thank')) {
      response = "You're very welcome! 😊\n\nIs there anything else I can help you with today?";
    }

    setState(() {
      _messages.add(ChatMessage(
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });

    // Scroll to bottom after bot response
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('GEG VPN Assistant'),
        backgroundColor: theme.isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFF8FAFC),
        foregroundColor: theme.isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _messages.clear();
                _messages.add(ChatMessage(
                  text: "Hello again! 👋 How can I help you today?\n\nQuick questions:\n• How to connect?\n• VPN on mobile data\n• Change server\n• Slow connection\n• Cancel subscription",
                  isUser: false,
                  timestamp: DateTime.now(),
                ));
              });
            },
          ),
        ],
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
            // Premium header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x4D22C55E), // 30% opacity
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.support_agent,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '24/7 AI Support',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Get instant help with your VPN',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + 1,
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    // Show typing indicator if bot is "thinking"
                    return _typingController.isAnimating 
                      ? _buildTypingIndicator(theme) 
                      : const SizedBox.shrink();
                  }
                  return _buildMessageBubble(_messages[index], theme);
                },
              ),
            ),
            // Quick suggestions
            _buildSuggestions(theme),
            _buildInputArea(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, ThemeService theme) {
    final isUser = message.isUser;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser 
            ? const Color(0xFF22C55E) 
            : (theme.isDarkMode ? const Color(0xFF21262D) : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(24),
            topRight: const Radius.circular(24),
            bottomLeft: isUser ? const Radius.circular(24) : const Radius.circular(6),
            bottomRight: isUser ? const Radius.circular(6) : const Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.isDarkMode 
                ? const Color(0xFF000000).withValues(alpha: 0.3)
                : const Color(0xFF808080).withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                fontSize: 16,
                color: isUser 
                  ? Colors.white 
                  : (theme.isDarkMode ? Colors.white : Colors.black87),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                fontSize: 11,
                color: isUser 
                  ? Colors.white70 
                  : (theme.isDarkMode ? Colors.white54 : Colors.black54),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(ThemeService theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
            bottomLeft: Radius.circular(6),
            bottomRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.isDarkMode 
                ? const Color(0xFF000000).withValues(alpha: 0.3)
                : const Color(0xFF808080).withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _typingController,
              builder: (context, child) {
                return Opacity(
                  opacity: (1 - _typingController.value).clamp(0.3, 1.0),
                  child: const Text(
                    'GEG Assistant is typing',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF22C55E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            AnimatedBuilder(
              animation: _typingController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -2 * _typingController.value * (1 - _typingController.value)),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF22C55E),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? const Color(0xFF000000).withValues(alpha: 0.3)
              : const Color(0xFF808080).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.isDarkMode ? const Color(0xFF30363D) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: theme.isDarkMode 
                      ? const Color(0xFF000000).withValues(alpha: 0.2)
                      : const Color(0xFF808080).withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _textController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ask me anything about GEG VPN...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  suffixIcon: Icon(Icons.chat_bubble_outline, color: Color(0xFF22C55E)),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x6622C55E), // This is #22C55E with 40% opacity
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  // Build quick suggestion buttons
  Widget _buildSuggestions(ThemeService theme) {
    // Only show suggestions if we have fewer than 5 messages
    if (_messages.length > 5) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _suggestions.map((suggestion) {
          return ActionChip(
            label: Text(
              suggestion,
              style: TextStyle(
                fontSize: 12,
                color: theme.isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            backgroundColor: theme.isDarkMode 
              ? const Color(0xFF30363D) 
              : const Color(0xFFF1F5F9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: theme.isDarkMode 
                  ? const Color(0xFF30363D)
                  : const Color(0xFFE2E8F0),
              ),
            ),
            onPressed: () {
              _textController.text = suggestion;
              _sendMessage();
            },
          );
        }).toList(),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}