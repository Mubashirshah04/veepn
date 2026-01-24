// TEMPORARILY DISABLED - Will re-enable when google_mobile_ads package is added back
import 'package:flutter/material.dart';

class HomeBannerAdWidget extends StatelessWidget {
  const HomeBannerAdWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Return empty container - ad will be shown when AdMob is re-added
    return const SizedBox.shrink();
  }
}

/*
ORIGINAL IMPLEMENTATION - Uncomment when adding google_mobile_ads back:

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../ads/ads_service.dart';

class HomeBannerAdWidget extends StatefulWidget {
  const HomeBannerAdWidget({super.key});

  @override
  State<HomeBannerAdWidget> createState() => _HomeBannerAdWidgetState();
}

// ... rest of original implementation ...
*/
