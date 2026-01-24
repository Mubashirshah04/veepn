class Server {
  final String id;
  final String name;
  final String location;
  final String flagAssetPath;
  final String configAssetPath;
  final int pingMs;
  final int loadPercent;
  final String protocol; // "OpenVPN"

  const Server({
    required this.id, 
    required this.name, 
    required this.location, 
    required this.flagAssetPath, 
    required this.configAssetPath, 
    required this.pingMs, 
    required this.loadPercent,
    required this.protocol,
  });
}


