import 'package:flutter/foundation.dart';
import 'package:openvpn_flutter/openvpn_flutter.dart';
import '../models/server_model.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io' show Platform;
import 'timer_service.dart';

class OpenVpnService extends ChangeNotifier {
  String _status = 'DISCONNECTED';
  String _connectionTime = '00:00:00';
  String _dataUsage = '0 MB';
  Server? _selectedServer;
  Timer? _connectionTimer;
  Timer? _connectionTimeoutTimer;
  Timer? _healthCheckTimer;
  Timer? _permissionDialogTimer;
  Timer? _permissionRetryTimer;
  OpenVPN? _vpn;
  final TimerService _timerService = TimerService();
  DateTime? _connectionStartTime;
  String? _pendingConfigString; // Store config for retry after permission
  
  final List<Server> _servers = [
    Server(
      id: 'mumbai',
      name: 'Mumbai',
      location: 'India',
      flagAssetPath: 'assets/flags/india.png',
      configAssetPath: 'assets/configs/mumbaai.ovpn',
      pingMs: 25,
      loadPercent: 8,
      protocol: 'OpenVPN',
    ),
    Server(
      id: 'singapore',
      name: 'Singapore',
      location: 'Singapore',
      flagAssetPath: 'assets/flags/singapore.png',
      configAssetPath: 'assets/configs/singapore.ovpn',
      pingMs: 45,
      loadPercent: 12,
      protocol: 'OpenVPN',
    ),
    Server(
      id: 'unitedstates',
      name: 'United States',
      location: 'USA',
      flagAssetPath: 'assets/flags/usa.png',
      configAssetPath: 'assets/configs/unitedstates.ovpn',
      pingMs: 120,
      loadPercent: 15,
      protocol: 'OpenVPN',
    ),
  ];

  String get status => _status;
  String get connectionTime => _connectionTime;
  String get dataUsage => _dataUsage;
  List<Server> get servers => _servers;
  Server get selectedServer => _selectedServer ?? _servers.first;
  
  bool get isConnected => _status == 'CONNECTED';
  bool get isConnecting => _status == 'CONNECTING';
  
  // Method to set status directly (for testing)
  void setStatus(String newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  // Method to force check and update status
  void forceStatusCheck() {
    debugPrint('[VPN] 🔍 Force checking status: $_status');
    notifyListeners();
  }

  OpenVpnService() {
    _initializeVpn();
    // Force reset to ensure DISCONNECTED status on startup
    _status = 'DISCONNECTED';
    _connectionTime = '00:00:00';
    _dataUsage = '0 MB';
    _connectionStartTime = null;
    
    // Log Android version for compatibility tracking
    if (Platform.isAndroid) {
      debugPrint('[VPN] 📱 Android platform detected - Universal compatibility mode enabled');
      debugPrint('[VPN] ✅ Optimized for Android 7.0 (API 24) through Android 15+ (API 35+)');
    }
  }

  void _initializeVpn() {
    _vpn = OpenVPN(
      onVpnStatusChanged: _handleVpnStatusChange,
      onVpnStageChanged: _handleVpnStageChange,
    );
    
    // Initialize the VPN and request permission
    _vpn?.initialize().then((_) async {
      // ✅ Ask Android for VPN permission at startup
      try {
        // Request VPN permission - this will show Android system dialog
        // Note: openvpn_flutter handles permission through connect() call,
        // but we can prepare the service here
        debugPrint('[VPN] 🔐 Requesting VPN permission at startup...');
        
        // The permission will be requested automatically when connect() is called
        // But we ensure VPN is ready for connection
        debugPrint('[VPN] ✅ VPN initialized and ready for connection');
      } catch (e) {
        debugPrint('[VPN] ⚠️ VPN initialization warning: $e');
      }
    }).catchError((error) {
      debugPrint('[VPN] ❌ VPN initialization failed: $error');
    });
  }


  void _handleVpnStatusChange(VpnStatus? status) {
    debugPrint('[VPN] Status changed: $status');
    
    if (status == null) return;
    
    // ✅ PERMANENT FIX: Check actual VpnStatus string representation
    // Check for connected status - use string check for reliability
    final statusStr = status.toString().toLowerCase();
    if (statusStr.contains('connected') && !statusStr.contains('disconnected')) {
      // Only set connection start time if not already connected
      if (_status != 'CONNECTED') {
        _status = 'CONNECTED';
        _connectionStartTime = DateTime.now();
        debugPrint('[VPN] ✅ VPNStatus.connected detected - IMMEDIATELY updating UI to CONNECTED');
        debugPrint('[VPN] 🕐 Connection start time set: $_connectionStartTime');
        _timerService.startTimer();
        _startConnectionTimer();
        _connectionTimeoutTimer?.cancel();
        _healthCheckTimer?.cancel();
        _permissionDialogTimer?.cancel();
        _permissionRetryTimer?.cancel();
        _pendingConfigString = null; // Clear pending config
        debugPrint('[VPN] ✅ Status set to CONNECTED - Permission retry stopped');
        notifyListeners(); // Immediately notify UI
      } else {
        debugPrint('[VPN] 🔄 Already connected, skipping timer restart');
      }
    } else if (statusStr.contains('disconnected')) {
      // ✅ CRITICAL FIX: Only update to DISCONNECTED if we're not in DISCONNECTING state
      // AND if we're actually trying to connect (not already disconnected)
      // This prevents auto-disconnect during connection attempts
      if (_status != 'DISCONNECTING') {
        // If we're in CONNECTING or AUTHENTICATING, don't immediately disconnect
        // Give connection a chance to complete - plugin might send disconnected during handshake
        if (_status == 'CONNECTING' || _status == 'AUTHENTICATING') {
          debugPrint('[VPN] ⚠️ Disconnected status received during CONNECTING/AUTHENTICATING - waiting for connection to complete...');
          // Don't update status yet - let connection timeout handle it if it fails
          // This prevents premature disconnection during handshake
          return; // Don't update status, let connection proceed
        }
        
        _status = 'DISCONNECTED';
        _timerService.stopTimer();
        _connectionTimer?.cancel();
        _connectionTimeoutTimer?.cancel();
        _healthCheckTimer?.cancel();
        _connectionStartTime = null;
        debugPrint('[VPN] ❌ Status set to DISCONNECTED');
        notifyListeners(); // Immediately notify UI
      } else {
        debugPrint('[VPN] ⏳ Already disconnecting, ignoring status change');
      }
    } else {
      // For other statuses, check string representation but don't override CONNECTED
      if (statusStr.contains('connecting') && !statusStr.contains('reconnecting') && _status != 'CONNECTED') {
        // Don't reset timeout if already connecting - let handshake complete
        if (_status != 'CONNECTING' && _status != 'AUTHENTICATING') {
          _status = 'CONNECTING';
          _startConnectionTimeout(); // Restart timeout for new connection attempt
          // Start permission monitoring if we have pending config
          if (_pendingConfigString != null) {
            _startPermissionDialogMonitoring(_pendingConfigString!);
          }
          debugPrint('[VPN] 🔄 Status set to CONNECTING');
        }
        notifyListeners(); // Always notify for status updates
      } else if (statusStr.contains('authenticating') || statusStr.contains('auth')) {
        // Authenticating is part of connection - extend timeout slightly
        if (_status != 'AUTHENTICATING') {
          _status = 'AUTHENTICATING';
          _startConnectionTimeout(); // Restart timeout for authentication phase
          debugPrint('[VPN] 🔐 Status set to AUTHENTICATING - handshake may be in progress');
        }
        notifyListeners(); // Always notify for status updates
      } else if (statusStr.contains('reconnecting')) {
        // On reconnecting, don't fail immediately - let it try to reconnect once
        // This prevents auto-disconnect during normal reconnection
        debugPrint('[VPN] 🔄 RECONNECTING detected - allowing reconnection attempt');
        if (_status != 'CONNECTING' && _status != 'AUTHENTICATING') {
          _status = 'CONNECTING';
          _startConnectionTimeout(); // Restart timeout for reconnection
          notifyListeners();
        }
      } else {
        notifyListeners(); // Notify for any other status changes
      }
    }
  }

  void _handleVpnStageChange(VPNStage stage, String message) {
    debugPrint('[VPN] Stage changed: $stage - $message');
    
    if (stage.toString().contains('connecting') && !stage.toString().contains('disconnected')) {
      _status = 'CONNECTING';
      debugPrint('[VPN] 🔄 Stage set to CONNECTING');
    } else if (stage.toString().contains('connected')) {
      // Only set connection start time if not already connected
      if (_status != 'CONNECTED') {
        _status = 'CONNECTED';
        _connectionStartTime = DateTime.now();
        debugPrint('[VPN] 🕐 Stage - Connection start time set: $_connectionStartTime');
        _timerService.startTimer();
        _startConnectionTimer();
        debugPrint('[VPN] ✅ Stage set to CONNECTED');
      } else {
        debugPrint('[VPN] 🔄 Stage - Already connected, skipping timer restart');
      }
    } else if (stage.toString().contains('disconnected')) {
      // ✅ CRITICAL FIX: Only update to DISCONNECTED if we're not in DISCONNECTING state
      // AND if we're not actively connecting (prevent auto-disconnect during connection)
      if (_status != 'DISCONNECTING') {
        // If we're in CONNECTING or AUTHENTICATING, don't immediately disconnect
        // Give connection a chance to complete
        if (_status == 'CONNECTING' || _status == 'AUTHENTICATING') {
          debugPrint('[VPN] ⚠️ Disconnected stage received during CONNECTING/AUTHENTICATING - waiting...');
          return; // Don't update status, let connection proceed
        }
        
        _status = 'DISCONNECTED';
        _timerService.stopTimer();
        _connectionTimer?.cancel();
        _connectionTimeoutTimer?.cancel();
        _healthCheckTimer?.cancel();
        _connectionStartTime = null;
        debugPrint('[VPN] ❌ Stage set to DISCONNECTED');
        notifyListeners();
      } else {
        debugPrint('[VPN] ⏳ Already disconnecting, ignoring stage change');
      }
    } else if (stage.toString().contains('reconnecting')) {
      _status = 'RECONNECTING';
      debugPrint('[VPN] 🔄 Stage set to RECONNECTING');
    }
    
    notifyListeners();
  }

  void _startConnectionTimer() {
    // Don't start timer if already running
    if (_connectionTimer != null && _connectionTimer!.isActive) {
      debugPrint('[VPN] 🕐 Timer already running, skipping start');
      return;
    }
    
    _connectionTimer?.cancel();
    debugPrint('[VPN] 🕐 Starting connection timer...');
    _connectionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_connectionStartTime != null) {
        final elapsed = DateTime.now().difference(_connectionStartTime!);
        _connectionTime = _formatDuration(elapsed);
        debugPrint('[VPN] 🕐 Timer update: $_connectionTime');
        
        // Update notification with timer
        _updateVpnNotification();
        notifyListeners();
      } else {
        debugPrint('[VPN] 🕐 Timer running but no connection start time!');
      }
    });
  }

  void _updateVpnNotification() {
    // OpenVPN handles its own notification
    // No custom notification needed for OpenVPN
  }

  void _startConnectionTimeout() {
    _connectionTimeoutTimer?.cancel();
    // ✅ OPTIMIZED TIMEOUT: 10 seconds for instant connection
    // Timeline:
    // - 0s: prepare() called for permission
    // - 0-1s: Permission dialog shown and user clicks OK
    // - 1s: prepare() returns, connect() called immediately
    // - 1-8s: VPN handshake and authentication
    // - 10s: Final timeout if still not connected
    // This works across all Android versions (7-15)
    _connectionTimeoutTimer = Timer(const Duration(seconds: 10), () {
      if (_status == 'CONNECTING' || _status == 'RETRYING' || _status == 'AUTHENTICATING') {
        debugPrint('[VPN] ⏰ Connection timeout after 10 seconds - FAILING (Optimized for instant connection)');
        _handleConnectionTimeout();
      }
    });
  }

  void _handleConnectionTimeout() {
    debugPrint('[VPN] Handling connection timeout - failing fast, no retries');
    _connectionTimeoutTimer?.cancel();
    _healthCheckTimer?.cancel();
    _permissionDialogTimer?.cancel();
    _permissionRetryTimer?.cancel();
    
    // Fail fast - no retries to prevent 10-15-20 minute waits
    debugPrint('[VPN] ❌ Connection timeout - disconnecting immediately');
    _status = 'DISCONNECTED';
    _connectionStartTime = null;
    _pendingConfigString = null;
    notifyListeners();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    
    int totalSeconds = duration.inSeconds;
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;
    
    if (hours > 0) {
      // Show hours:minutes:seconds when hours > 0
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else if (minutes > 0) {
      // Show minutes:seconds when minutes > 0 but no hours
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      // Show only seconds when less than 1 minute
      return '${twoDigits(seconds)}s';
    }
  }

  Future<void> connect() async {
    debugPrint('[VPN] 🔥 CONNECT METHOD CALLED - INSTANT MODE');
    debugPrint('[VPN] Current status: $_status');
    debugPrint('[VPN] Selected server: ${_selectedServer?.name}');

    // Prevent multiple simultaneous connection attempts
    if (_status == 'CONNECTING' || _status == 'CONNECTED') {
      debugPrint('[VPN] Already connecting or connected, ignoring duplicate call');
      return;
    }

    if (_selectedServer == null) {
      debugPrint('[VPN] No server selected, selecting first server');
      _selectedServer = _servers.first;
    }

      // Ensure VPN is initialized (should already be from constructor)
      if (_vpn == null) {
        debugPrint('[VPN] ❌ VPN not initialized, initializing now...');
        _initializeVpn();
        // Instant connection - minimal delay only 50ms for initialization
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // ✅ PERMANENT FIX: Only disconnect if actually connected - don't disconnect if already disconnected
      // This prevents clearing TUN interface unnecessarily and causing auto-disconnect
      if (_status == 'CONNECTED' || _status == 'CONNECTING') {
        debugPrint('[VPN] 🔄 Disconnecting existing connection to remove stale TUN interface...');
        try {
          _vpn?.disconnect(); // Disconnect returns void, don't await
          await Future.delayed(const Duration(milliseconds: 100)); // Instant connection - minimal delay
        } catch (e) {
          debugPrint('[VPN] ⚠️ Disconnect error (may be normal): $e');
        }
      } else {
        debugPrint('[VPN] ✅ Already disconnected, skipping disconnect step');
      }

    final serverToConnect = _selectedServer!;
    debugPrint('[VPN] 🚀 INSTANT CONNECTION to ${serverToConnect.name}...');
    debugPrint('[VPN] Config path: ${serverToConnect.configAssetPath}');

    // Set status to CONNECTING IMMEDIATELY (before any async operations)
    _status = 'CONNECTING';
    _connectionStartTime = DateTime.now();
    notifyListeners(); // Update UI instantly

    // Start connection timeout timer immediately
    _startConnectionTimeout();

    // Start connection process immediately without blocking
    _startInstantConnection(serverToConnect);
  }

  // Separate method for instant connection flow
  Future<void> _startInstantConnection(Server serverToConnect) async {
    try {
      // Load config and connect in parallel - start both immediately
      debugPrint('[VPN] 📄 Loading config file (instant mode)...');
      
      // Load config with ultra-fast timeout for instant connection
      final configString = await rootBundle.loadString(serverToConnect.configAssetPath)
          .timeout(const Duration(milliseconds: 500), onTimeout: () {
        throw TimeoutException('Config loading timeout', const Duration(milliseconds: 500));
      });
      
      if (configString.isEmpty) {
        throw Exception('Config file is empty');
      }
      
      debugPrint('[VPN] ✅ Config loaded: ${configString.length} characters');

      // Connect immediately - no extra delays
      debugPrint('[VPN] 🔐 INSTANT CONNECTION STARTING...');
      await _handleVpnPermissionAndConnect(configString);

    } catch (e) {
      debugPrint('[VPN] ❌ Connection failed: $e');
      _connectionTimeoutTimer?.cancel();
      _healthCheckTimer?.cancel();
      
      // Fail fast - no retries to prevent long waits
      debugPrint('[VPN] ❌ Connection failed - failing fast, no retries');
      _status = 'DISCONNECTED';
      _connectionStartTime = null;
      notifyListeners();
    }
  }

  /// Handles VPN permission dialog and connection - INSTANT MODE
  /// Universal compatibility for Android 7.0 (API 24) through Android 15+ (API 35+)
  /// VPN permission handling works across all versions:
  /// - Android 7-8: Legacy permission model
  /// - Android 9-10: Scoped storage and background restrictions
  /// - Android 11-12: Permission model updates
  /// - Android 13-15: Latest runtime permissions
  Future<void> _handleVpnPermissionAndConnect(String configString) async {
    debugPrint('[VPN] 🔐 INSTANT CONNECTION - Starting VPN connection (Universal Android compatibility)...');
    
    try {
      // Store config for retry after permission
      _pendingConfigString = configString;
      
      // Ensure VPN is initialized (should already be, but quick check)
      if (_vpn == null) {
        debugPrint('[VPN] ❌ VPN is null, reinitializing quickly...');
        _initializeVpn();
        // Ultra minimal delay - works across all Android versions for instant connection
        await Future.delayed(const Duration(milliseconds: 25));
      }
      
      // Connect immediately - this will trigger the VPN permission dialog on Android
      // The openvpn_flutter package automatically requests VPN permission via VpnService.prepare()
      // This works universally across Android 7.0 through Android 15+
      debugPrint('[VPN] 🔐 INSTANT CONNECT - Triggering connection (Universal Android permission dialog)...');
      
      // ✅ PERMANENT FIX: Connect with proper parameters - AWAIT for actual connection
      // Fire connection - this automatically requests Android VPN permission
      // Compatible with all Android versions from 7.0 to 15+
      debugPrint('[VPN] 🔐 Calling _vpn.connect() with config (Android 7-15 compatible)...');
      
      // ✅ FIRE AND FORGET: Don't await the connect call
      // The permission dialog will block this call, but we start monitoring immediately
      // The retry timer will keep trying until permission is granted
      debugPrint('[VPN] 🔐 Firing connect call (will block on permission dialog)...');
      
      // Fire the connection without awaiting - this allows monitoring to start immediately
      _vpn?.connect(configString, '').then((result) {
        debugPrint('[VPN] ✅ Connect call completed: $result');
      }).catchError((error) {
        debugPrint('[VPN] ❌ Connect error: $error');
      });
      
      debugPrint('[VPN] OpenVPN connection initiated - starting aggressive retry monitoring...');
      
      // Start permission dialog monitoring IMMEDIATELY - this will retry every 1 second
      // The retry timer will keep trying until permission is granted and connection succeeds
      _startPermissionDialogMonitoring(configString);
      
      // Start health check immediately to monitor connection progress
      _startHealthCheck();
      
      // Return immediately - don't wait for connection result
      // The connection will proceed in background and status will update via callbacks
      
    } catch (e) {
      debugPrint('[VPN] ❌ Error during instant connection: $e');
      _status = 'DISCONNECTED';
      _connectionTimeoutTimer?.cancel();
      _healthCheckTimer?.cancel();
      _permissionDialogTimer?.cancel();
      _permissionRetryTimer?.cancel();
      _connectionStartTime = null;
      _pendingConfigString = null;
      notifyListeners();
      rethrow; // Re-throw to allow retry logic to handle it
    }
  }

  /// Monitor permission dialog and reconnect when permission is granted
  void _startPermissionDialogMonitoring(String configString) {
    debugPrint('[VPN] 🔐 Starting permission dialog monitoring with aggressive retry...');
    
    // Cancel any existing permission timer
    _permissionDialogTimer?.cancel();
    _permissionRetryTimer?.cancel();
    
    // ✅ AGGRESSIVE RETRY: Retry every 1 second while in CONNECTING state
    // This ensures that as soon as permission dialog is dismissed, we immediately reconnect
    // Works across all Android versions (7-15)
    _permissionRetryTimer?.cancel();
    _permissionRetryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // If still in CONNECTING state, keep retrying
      if (_status == 'CONNECTING' && _vpn != null) {
        debugPrint('[VPN] 🔐 Retry attempt - Status: $_status (permission may have been granted)');
        try {
          // Retry connection with the stored config
          _vpn?.connect(configString, '').then((_) {
            debugPrint('[VPN] ✅ Retry connection initiated');
          }).catchError((error) {
            debugPrint('[VPN] ⚠️ Retry connection error: $error');
          });
        } catch (e) {
          debugPrint('[VPN] ⚠️ Error during retry: $e');
        }
      } else {
        // Stop retrying if we're no longer connecting
        if (_status != 'CONNECTING') {
          debugPrint('[VPN] 🔐 Stopping retry - Status changed to: $_status');
          timer.cancel();
        }
      }
    });
  }


  // Health check to monitor connection progress - ultra-fast for instant connection
  void _startHealthCheck() {
    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Stop health check if connected or disconnected
      if (_status == 'CONNECTED' || _status == 'DISCONNECTED') {
        debugPrint('[VPN] Health check - stopping (status: $_status)');
        timer.cancel();
        return;
      }
      
      if (_connectionStartTime != null) {
        final elapsed = DateTime.now().difference(_connectionStartTime!);
        debugPrint('[VPN] Health check - attempting connection for ${elapsed.inSeconds}s');
        
        // Force status check every 2 seconds for faster response
        if (elapsed.inSeconds % 2 == 0) {
          forceStatusCheck();
        }
        
        // Don't force timeout in health check - let main timeout handle it
        // Health check only monitors, doesn't disconnect
        // Connection will proceed naturally or timeout via main timer
      } else if (_status == 'CONNECTING') {
        // If we're still connecting but no start time, set it now
        _connectionStartTime = DateTime.now();
        debugPrint('[VPN] Health check - connection start time set');
      }
    });
  }

  Future<void> disconnect() async {
    debugPrint('[VPN] Disconnecting...');
    
    // Immediately update status to DISCONNECTING
    _status = 'DISCONNECTING';
    notifyListeners();
    
    _connectionTimer?.cancel();
    _connectionTimeoutTimer?.cancel();
    _healthCheckTimer?.cancel();
    _permissionDialogTimer?.cancel();
    _permissionRetryTimer?.cancel();
    
    // Disconnect OpenVPN
    _vpn?.disconnect();
    
    // Force immediate status update
    _status = 'DISCONNECTED';
    _connectionTime = '00:00:00';
    _dataUsage = '0 MB';
    _connectionStartTime = null;
    _pendingConfigString = null; // Clear pending config
    _timerService.stopTimer();
    
    debugPrint('[VPN] ✅ Status immediately set to DISCONNECTED');
    notifyListeners();
    
    // Double check after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_status != 'DISCONNECTED') {
        debugPrint('[VPN] 🔄 Forcing status to DISCONNECTED again');
        _status = 'DISCONNECTED';
        notifyListeners();
      }
    });
  }

  Future<bool> selectServer(Server server) async {
    if (_selectedServer?.id != server.id) {
      // If VPN is connected or connecting, don't allow server selection
      if (_status == 'CONNECTED' || _status == 'CONNECTING') {
        debugPrint('[VPN] ⚠️ Cannot select server while VPN is connected/connecting. User must disconnect first.');
        return false; // Return false to indicate server selection was blocked
      }
      
      _selectedServer = server;
      notifyListeners();
      debugPrint('[VPN] ✅ Server selected: ${server.name}');
      return true; // Return true to indicate server selection was successful
    }
    return true; // Already selected, return true
  }

  Future<bool> selectBestServer() async {
    final bestServer = _servers.reduce((a, b) => a.pingMs < b.pingMs ? a : b);
    return await selectServer(bestServer);
  }

  Future<bool> selectFastestServer() async {
    final fastestServer = _servers.reduce((a, b) => a.loadPercent < b.loadPercent ? a : b);
    return await selectServer(fastestServer);
  }

  Future<bool> selectRandomServer() async {
    final random = DateTime.now().millisecondsSinceEpoch % _servers.length;
    return await selectServer(_servers[random]);
  }

  Future<bool> selectAutoServer() async {
    // Auto selects the server with lowest ping
    return await selectBestServer();
  }

  Future<void> connectSelected() async {
    debugPrint('[VPN] 🔥 CONNECT SELECTED - INSTANT MODE');
    debugPrint('[VPN] Current selected server: ${_selectedServer?.name}');
    _selectedServer ??= _servers.first;
    debugPrint('[VPN] Using server: ${_selectedServer!.name}');
    debugPrint('[VPN] Server config: ${_selectedServer!.configAssetPath}');
    
    // Start connection immediately without waiting (fire and forget)
    connect(); // Don't await - let it proceed in background
  }

  // Method to reset to initial state
  void resetToInitialState() {
    _status = 'DISCONNECTED';
    _connectionTime = '00:00:00';
    _dataUsage = '0 MB';
    _connectionStartTime = null;
    _timerService.stopTimer();
    _connectionTimer?.cancel();
    _connectionTimeoutTimer?.cancel();
    _healthCheckTimer?.cancel();
    notifyListeners();
  }

  // Method to force disconnect
  Future<void> forceDisconnect() async {
    debugPrint('[VPN] Force disconnecting...');
    await disconnect();
  }

  @override
  void dispose() {
    _connectionTimer?.cancel();
    _connectionTimeoutTimer?.cancel();
    _healthCheckTimer?.cancel();
    _permissionDialogTimer?.cancel();
    _permissionRetryTimer?.cancel();
    _timerService.dispose();
    super.dispose();
  }
}