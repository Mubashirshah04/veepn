import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:gegvpnapp/models/server_model.dart';
import 'dart:async';
import 'dart:io' show Platform;

class VpnConnectionService extends ChangeNotifier {
  static const int MAX_RETRY_ATTEMPTS = 3;
  static const int PERMISSION_DIALOG_TIMEOUT = 10; // seconds
  
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _isMobileData = false;
  String _connectionStatus = 'DISCONNECTED';
  int _retryCount = 0;
  OpenVPN? _vpn;
  String _activeProtocol = 'OpenVPN';
  Server? _activeServer;
  
  // Timers
  Timer? _connectionTimer;
  Timer? _permissionDialogTimer;
  Timer? _retryTimer;
  
  // Getters
  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;
  bool get isMobileData => _isMobileData;
  String get connectionStatus => _connectionStatus;
  int get retryCount => _retryCount;
  String get activeProtocol => _activeProtocol;
  Server? get activeServer => _activeServer;
  
  VpnConnectionService() {
    _initializeVpn();
    _checkInitialConnectivity();
  }
  
  
  // Initialize VPN service
  void _initializeVpn() {
    _vpn = OpenVPN(
      onVpnStatusChanged: _handleVpnStatusChange,
      onVpnStageChanged: _handleVpnStageChange,
    );
    
    _vpn?.initialize();
    debugPrint('[VpnConnectionService] VPN initialized');
  }
  
  // Handle VPN status changes
  void _handleVpnStatusChange(dynamic data) {
    final statusStr = data.toString().toUpperCase();
    debugPrint('[VpnConnectionService] Status changed: $statusStr');
    
    // Cancel permission dialog timer when we get a real status
    _permissionDialogTimer?.cancel();
    
    if (statusStr.contains('CONNECTED')) {
      _handleConnectedState();
    } else if (statusStr.contains('DISCONNECTED') || statusStr.contains('IDLE')) {
      _handleDisconnectedState();
    } else if (statusStr.contains('CONNECTING') || statusStr.contains('WAIT')) {
      _handleConnectingState();
    } else if (statusStr.contains('FAILED') || statusStr.contains('ERROR')) {
      _handleErrorState();
    }
    
    notifyListeners();
  }
  
  // Handle VPN stage changes
  void _handleVpnStageChange(dynamic stage, String message) {
    debugPrint('[VpnConnectionService] Stage: $stage, Message: $message');
  }
  
  // Handle connected state
  void _handleConnectedState() {
    _isConnected = true;
    _isConnecting = false;
    _connectionStatus = 'CONNECTED';
    _retryCount = 0; // Reset retry count on successful connection
    
    // Cancel all timers
    _connectionTimer?.cancel();
    _permissionDialogTimer?.cancel();
    _retryTimer?.cancel();
    
    debugPrint('[VpnConnectionService] ✅ VPN Connected Successfully');
  }
  
  // Handle disconnected state
  void _handleDisconnectedState() {
    _isConnected = false;
    _isConnecting = false;
    _connectionStatus = 'DISCONNECTED';
    
    debugPrint('[VpnConnectionService] ❌ VPN Disconnected');
  }
  
  // Handle connecting state
  void _handleConnectingState() {
    // Only update if not already connected
    if (!_isConnected) {
      _isConnecting = true;
      _connectionStatus = 'CONNECTING';
      
      // Start permission dialog timer for first connection attempt
      if (_retryCount == 0) {
        _startPermissionDialogTimer();
      }
      
      debugPrint('[VpnConnectionService] 🔄 VPN Connecting...');
    }
  }
  
  // Handle error state
  void _handleErrorState() {
    _isConnected = false;
    _isConnecting = false;
    _connectionStatus = 'ERROR';
    
    // Cancel all timers
    _connectionTimer?.cancel();
    _permissionDialogTimer?.cancel();
    
    debugPrint('[VpnConnectionService] ⚠️ VPN Connection Error');
    
    // Attempt retry if within limits
    if (_retryCount < MAX_RETRY_ATTEMPTS) {
      _scheduleRetry();
    }
  }
  
  // Start permission dialog timer
  void _startPermissionDialogTimer() {
    _permissionDialogTimer?.cancel();
    _permissionDialogTimer = Timer(Duration(seconds: PERMISSION_DIALOG_TIMEOUT), () {
      // If still connecting after timeout, it might be stuck on permission dialog
      if (_isConnecting && !_isConnected) {
        debugPrint('[VpnConnectionService] ⏰ Permission dialog timeout - may be stuck');
        // This is where we would handle the permission dialog issue
        _handlePermissionDialogStuck();
      }
    });
  }
  
  // Handle when connection might be stuck on permission dialog
  void _handlePermissionDialogStuck() {
    debugPrint('[VpnConnectionService] 🔄 Handling potential permission dialog stuck issue');
    
    // On Android, the permission dialog can cause the connection to appear stuck
    // We'll try to reconnect to ensure the VPN service is properly initialized
    if (Platform.isAndroid) {
      // Schedule a reconnect attempt
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(milliseconds: 1000), () {
        // The connection might resume automatically, so we check first
        if (_isConnecting && !_isConnected) {
          debugPrint('[VpnConnectionService] 🔄 Attempting to resolve permission dialog issue');
          // This would be handled in the UI layer with user interaction
        }
      });
    }
  }
  
  // Schedule retry attempt
  void _scheduleRetry() {
    _retryCount++;
    debugPrint('[VpnConnectionService] Scheduling retry attempt $_retryCount/$MAX_RETRY_ATTEMPTS');
    
    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 3), () {
      // Retry connection
      // This would be called from the UI layer
    });
  }
  
  // Check initial connectivity
  Future<void> _checkInitialConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    _isMobileData = connectivityResult == ConnectivityResult.mobile;
    debugPrint('[VpnConnectionService] Initial connectivity: ${_isMobileData ? "Mobile Data" : "WiFi"}');
    notifyListeners();
  }
  
  // Connect to VPN with enhanced handling
  Future<bool> connect(Server server) async {
    if (_isConnected) return true;
    
    try {
      // Store active server
      _activeServer = server;
      _activeProtocol = server.protocol;
      
      // Update state
      _isConnecting = true;
      _connectionStatus = 'CONNECTING';
      _retryCount = 0; // Reset retry count for new connection attempt
      notifyListeners();
      
      // Check current connectivity
      await _checkConnectivity();
      
      // Read config file - always use rootBundle for assets
      String configFile;
      
      // OpenVPN configs are always in assets
      configFile = await rootBundle.loadString(server.configAssetPath);
      
      // Connect using OpenVPN
      debugPrint('[VpnConnectionService] 🚀 Attempting VPN connection using OpenVPN...');
      
      await _vpn?.connect(configFile, '');
      
      // Start monitoring
      _startConnectionMonitoring();
      return true;
    } catch (e) {
      debugPrint('[VpnConnectionService] ❌ Connection failed: $e');
      _handleConnectionError(e.toString());
      return false;
    }
  }
  
  // Enhanced connection with permission dialog handling
  Future<bool> connectWithPermissionHandling(Server server) async {
    if (_isConnected) return true;
    
    try {
      // Store active server
      _activeServer = server;
      _activeProtocol = server.protocol;
      
      // OpenVPN connection handling:
      // Update state
      _isConnecting = true;
      _connectionStatus = 'CONNECTING';
      _retryCount = 0;
      notifyListeners();
      
      // Check connectivity
      await _checkConnectivity();
      
      // Read config file
      final configString = await rootBundle.loadString(server.configAssetPath);
      
      // First connection attempt (may trigger permission dialog)
      debugPrint('[VpnConnectionService] 🔐 First OpenVPN connection attempt (may trigger permission dialog)');
      await _vpn?.connect(configString, '');
      
      // Start monitoring
      _startConnectionMonitoring();
      
      // Wait a bit to see if connection proceeds
      await Future.delayed(const Duration(seconds: 2));
      
      // If still connecting, implement smart handling
      if (_isConnecting && !_isConnected) {
        debugPrint('[VpnConnectionService] 🧠 Implementing smart permission handling');
        return await _smartPermissionHandling(server);
      }
      
      return true;
    } catch (e) {
      debugPrint('[VpnConnectionService] ❌ Connection failed: $e');
      return await _handleConnectionFailure(server);
    }
  }
  
  // Smart permission handling
  Future<bool> _smartPermissionHandling(Server server) async {
    // Wait for permission dialog to be handled (up to 15 seconds)
    for (int i = 0; i < 5; i++) {
      await Future.delayed(const Duration(seconds: 3));
      
      // If connected, we're done
      if (_isConnected) {
        debugPrint('[VpnConnectionService] ✅ Connected after permission handling');
        return true;
      }
      
      // If disconnected, try reconnecting
      if (!_isConnecting && !_isConnected) {
        debugPrint('[VpnConnectionService] 🔄 Reconnecting after permission dialog');
        try {
          // Read config file again
          final configString = await rootBundle.loadString(server.configAssetPath);
          
          // Only OpenVPN is handled here now
          await _vpn?.connect(configString, '');
        } catch (e) {
          debugPrint('[VpnConnectionService] ❌ Reconnection failed: $e');
        }
      }
    }
    
    // If still not connected, it's likely a real connection issue
    if (!_isConnected) {
      debugPrint('[VpnConnectionService] ❌ Connection failed after permission handling');
      return false;
    }
    
    return true;
  }
  
  // Handle connection failure
  Future<bool> _handleConnectionFailure(Server server) async {
    // OpenVPN connection retry handling
    _retryCount++;
    
    if (_retryCount <= MAX_RETRY_ATTEMPTS) {
      debugPrint('[VpnConnectionService] 🔄 Retrying connection (attempt $_retryCount)');
      
      // Wait before retry
      await Future.delayed(const Duration(seconds: 2));
      
      // Try again
      return await connectWithPermissionHandling(server);
    } else {
      debugPrint('[VpnConnectionService] ❌ Max retry attempts reached');
      _handleErrorState();
      return false;
    }
  }
  
  // Start connection monitoring
  void _startConnectionMonitoring() {
    // Start connection monitoring for OpenVPN
    
    // Cancel existing timer
    _connectionTimer?.cancel();
    
    // Only start timer for OpenVPN
    _connectionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // This timer can be used for additional monitoring if needed
    });
  }
  
  // Handle connection error
  void _handleConnectionError(String error) {
    _isConnecting = false;
    _connectionStatus = 'ERROR';
    _retryCount++;
    
    debugPrint('[VpnConnectionService] Connection error: $error');
    
    // Schedule retry if within limits
    if (_retryCount <= MAX_RETRY_ATTEMPTS) {
      _scheduleRetry();
    } else {
      notifyListeners();
    }
  }
  
  // Check current connectivity
  Future<void> _checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    _isMobileData = connectivityResult == ConnectivityResult.mobile;
    debugPrint('[VpnConnectionService] Current connectivity: ${_isMobileData ? "Mobile Data" : "WiFi"}');
    notifyListeners();
  }
  
  // Config validation removed - OpenVPN handles its own config validation
  //   // ... validation logic ...
  // }
  
  // Disconnect from VPN
  Future<void> disconnect() async {
    try {
      _isConnecting = false;
      _connectionStatus = 'DISCONNECTING';
      notifyListeners();
      
      // Disconnect OpenVPN
      _vpn?.disconnect();
      
      // Update state
      _isConnected = false;
      _connectionStatus = 'DISCONNECTED';
      
      // Cancel all timers
      _connectionTimer?.cancel();
      _permissionDialogTimer?.cancel();
      _retryTimer?.cancel();
      
      debugPrint('[VpnConnectionService] ✅ VPN Disconnected');
    } catch (e) {
      debugPrint('[VpnConnectionService] ❌ Disconnect failed: $e');
      _connectionStatus = 'DISCONNECTED'; // Assume disconnected anyway
      _isConnected = false;
    } finally {
      notifyListeners();
    }
  }
  
  // Force disconnect (for stuck connections)
  Future<void> forceDisconnect() async {
    debugPrint('[VpnConnectionService] 🔥 Force disconnecting VPN');
    
    // Cancel all timers
    _connectionTimer?.cancel();
    _permissionDialogTimer?.cancel();
    _retryTimer?.cancel();
    
    try {
      // Force disconnect OpenVPN
      _vpn?.disconnect();
    } catch (e) {
      debugPrint('[VpnConnectionService] ❌ Force disconnect error: $e');
    }
    
    // Reset state
    _isConnected = false;
    _isConnecting = false;
    _connectionStatus = 'DISCONNECTED';
    _retryCount = 0;
    
    notifyListeners();
    debugPrint('[VpnConnectionService] ✅ Force disconnect completed');
  }
  
  // Dispose service
  @override
  void dispose() {
    _connectionTimer?.cancel();
    _permissionDialogTimer?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }
}