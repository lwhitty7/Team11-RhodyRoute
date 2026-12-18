// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your widget name, define your parameter, and then add the
// boilerplate code using the `</>` button on the right!
import '/app_state.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

class UriCampusMap extends StatefulWidget {
  const UriCampusMap({
    super.key,
    this.width,
    this.height,
    required this.center,
    required this.zoom,
    required this.mapStyle,
    this.routeCoordinates,
    this.currentLocation,
    this.hasCurrentLocation,
    this.followUser,
    this.recenterTrigger,
    this.hazards,
  });

  final double? width;
  final double? height;
  final LatLng center;
  final int zoom;
  final String mapStyle;
  final List<LatLng>? routeCoordinates;
  final LatLng? currentLocation;
  final bool? hasCurrentLocation;
  final bool? followUser;
  final int? recenterTrigger;
  final List<HazardCollectionsRecord>? hazards;

  @override
  State<UriCampusMap> createState() => _UriCampusMapState();
}

class _UriCampusMapState extends State<UriCampusMap> {
  gmaps.GoogleMapController? _controller;
  bool _programmaticCameraMove = false;

  Timer? _expirationTimer;

  // Custom marker images.
  gmaps.BitmapDescriptor? _destinationMarkerIcon;
  gmaps.BitmapDescriptor? _hazardMarkerIcon;

  @override
  void initState() {
    super.initState();

    _loadCustomMarkerIcons();

    // Synchronize Firestore hazards with App State.
    _scheduleHazardSync();

    // Refresh periodically so expired hazards disappear
    // from the map and the routing data.
    _expirationTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        if (mounted) {
          _syncActiveHazardsToAppState();
          setState(() {});
        }
      },
    );
  }

  @override
  void dispose() {
    _expirationTimer?.cancel();
    super.dispose();
  }

  gmaps.MapType _resolveMapType(String style) {
    switch (style) {
      case 'Terrain':
        return gmaps.MapType.terrain;
      case 'Satellite':
        return gmaps.MapType.satellite;
      case 'Hybrid':
        return gmaps.MapType.hybrid;
      default:
        return gmaps.MapType.normal;
    }
  }

  bool get _hasUserLocation =>
      widget.currentLocation != null && widget.hasCurrentLocation == true;

  // Gets expiration time.
  // Falls back to CreatedTime + TimeToExpire for older reports.
  DateTime? _getExpirationTime(
    HazardCollectionsRecord hazard,
  ) {
    if (hazard.expiresAt != null) {
      return hazard.expiresAt;
    }

    final createdTime = hazard.createdTime;
    final duration = hazard.timeToExpire;

    if (createdTime != null && duration != null) {
      return createdTime.add(
        Duration(hours: duration),
      );
    }

    return null;
  }

  bool _isHazardActive(
    HazardCollectionsRecord hazard,
    DateTime currentTime,
  ) {
    final expiration = _getExpirationTime(hazard);

    // Keep older reports visible if they have no expiration data.
    if (expiration == null) {
      return true;
    }

    return expiration.isAfter(currentTime);
  }

  // Copies active Firestore hazard locations into App State.
  // The routing function uses this List<LatLng>.
  void _syncActiveHazardsToAppState() {
    final hazardDocuments = widget.hazards;

    // Do not clear existing hazards while the query is loading.
    if (hazardDocuments == null) return;

    final now = DateTime.now();
    final locations = <LatLng>[];

    for (final hazard in hazardDocuments) {
      final location = hazard.location;

      if (location == null || !_isHazardActive(hazard, now)) {
        continue;
      }

      locations.add(location);
    }

    // Avoid unnecessary App State updates.
    final existing = FFAppState().activeHazards;

    var changed = existing.length != locations.length;

    if (!changed) {
      for (var i = 0; i < locations.length; i++) {
        if (existing[i].latitude != locations[i].latitude ||
            existing[i].longitude != locations[i].longitude) {
          changed = true;
          break;
        }
      }
    }

    if (changed) {
      FFAppState().update(() {
        FFAppState().activeHazards = locations;
      });
    }
  }

  // Schedule synchronization after the current frame.
  void _scheduleHazardSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncActiveHazardsToAppState();
      }
    });
  }

  String _formatRemainingTime(DateTime expiration) {
    final remaining = expiration.difference(DateTime.now());

    if (remaining.inSeconds <= 0) {
      return 'Expired';
    }

    if (remaining.inHours >= 1) {
      return '${remaining.inHours} hr '
          '${remaining.inMinutes % 60} min remaining';
    }

    if (remaining.inMinutes >= 1) {
      return '${remaining.inMinutes} min remaining';
    }

    return '${remaining.inSeconds} sec remaining';
  }

  // Generates a custom PNG marker instead of using Google's
  // default red marker.
  Future<Uint8List> _createMarkerImage(
    Color markerColor, {
    required bool isHazard,
  }) async {
    const int width = 48;
    const int height = 60;
    const double markerScale = 0.75;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    // Scale both marker images to 75% of their original size.
    canvas.scale(markerScale);

    // Draw the pin shape.
    final pinPath = ui.Path()
      ..moveTo(24, 57)
      ..cubicTo(19, 49, 4, 32, 4, 21)
      ..cubicTo(4, 10, 12, 3, 24, 3)
      ..cubicTo(36, 3, 44, 10, 44, 21)
      ..cubicTo(44, 32, 29, 49, 24, 57)
      ..close();

    // White outline.
    final outlinePaint = ui.Paint()
      ..color = Colors.white
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = ui.StrokeJoin.round;

    canvas.drawPath(pinPath, outlinePaint);

    // Fill the pin.
    final fillPaint = ui.Paint()
      ..color = markerColor
      ..style = ui.PaintingStyle.fill;

    canvas.drawPath(pinPath, fillPaint);

    final whitePaint = ui.Paint()
      ..color = Colors.white
      ..style = ui.PaintingStyle.fill;

    if (isHazard) {
      // White exclamation mark for hazards.
      final exclamationPaint = ui.Paint()
        ..color = Colors.white
        ..strokeWidth = 3.2
        ..strokeCap = ui.StrokeCap.round;

      canvas.drawLine(
        const ui.Offset(24, 14),
        const ui.Offset(24, 25),
        exclamationPaint,
      );

      canvas.drawCircle(
        const ui.Offset(24, 31),
        1.8,
        whitePaint,
      );
    } else {
      // White center dot for destinations.
      canvas.drawCircle(
        const ui.Offset(24, 21),
        6,
        whitePaint,
      );
    }

    final picture = recorder.endRecording();

    final image = await picture.toImage(
      (width * markerScale).round(),
      (height * markerScale).round(),
    );

    final byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    if (byteData == null) {
      throw Exception('Could not generate marker image.');
    }

    return byteData.buffer.asUint8List();
  }

  // Creates both custom marker icons.
  Future<void> _loadCustomMarkerIcons() async {
    try {
      final destinationBytes = await _createMarkerImage(
        const Color(0xFF4285F4),
        isHazard: false,
      );

      final hazardBytes = await _createMarkerImage(
        const Color(0xFFF39C12),
        isHazard: true,
      );

      if (!mounted) return;

      setState(() {
        _destinationMarkerIcon =
            gmaps.BitmapDescriptor.fromBytes(destinationBytes);

        _hazardMarkerIcon = gmaps.BitmapDescriptor.fromBytes(hazardBytes);
      });
    } catch (e) {
      debugPrint('Custom marker generation error: $e');
    }
  }

  // Opens the expanded hazard details, including its uploaded photo.
  void _showHazardDetails(
    HazardCollectionsRecord hazard,
  ) {
    final title = hazard.title?.trim().isNotEmpty == true
        ? hazard.title!
        : 'Reported Hazard';

    final hazardType = hazard.hazardType ?? 'Hazard';
    final description = hazard.description ?? '';
    final photoUrl = hazard.photoUrl;
    final expiration = _getExpirationTime(hazard);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      hazardType,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),

                  if (description.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],

                  // Display uploaded hazard photo when available.
                  if (photoUrl != null && photoUrl.trim().isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'Reported Photo',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        photoUrl,
                        width: double.infinity,
                        height: 190,
                        fit: BoxFit.cover,
                        loadingBuilder: (
                          context,
                          child,
                          loadingProgress,
                        ) {
                          if (loadingProgress == null) {
                            return child;
                          }

                          return SizedBox(
                            height: 190,
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes !=
                                        null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return Container(
                            height: 120,
                            width: double.infinity,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image_outlined,
                                  size: 32,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Unable to load photo',
                                  style: TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          color: Colors.grey,
                          size: 21,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Time remaining',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                expiration != null
                                    ? _formatRemainingTime(expiration)
                                    : 'Expiration unavailable',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _moveCamera(
    gmaps.CameraUpdate update,
  ) async {
    final controller = _controller;

    if (controller == null) return;

    _programmaticCameraMove = true;

    try {
      await controller.animateCamera(update);
    } catch (e) {
      debugPrint('Campus map camera error: $e');
    } finally {
      _programmaticCameraMove = false;
    }
  }

  void _recenterOnUser() {
    if (_controller == null || !_hasUserLocation) return;

    final location = widget.currentLocation!;

    _moveCamera(
      gmaps.CameraUpdate.newLatLngZoom(
        gmaps.LatLng(
          location.latitude,
          location.longitude,
        ),
        widget.zoom.toDouble(),
      ),
    );
  }

  void _followCurrentLocation() {
    if (_controller == null || widget.followUser != true || !_hasUserLocation) {
      return;
    }

    final location = widget.currentLocation!;

    _moveCamera(
      gmaps.CameraUpdate.newLatLng(
        gmaps.LatLng(
          location.latitude,
          location.longitude,
        ),
      ),
    );
  }

  void _handleCameraMoveStarted() {
    if (_programmaticCameraMove) return;

    if (widget.followUser == true) {
      FFAppState().update(() {
        FFAppState().isFollowingUser = false;
      });
    }
  }

  @override
  void didUpdateWidget(
    covariant UriCampusMap oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    // Synchronize when the Firestore hazard query changes.
    if (oldWidget.hazards != widget.hazards) {
      _scheduleHazardSync();
    }

    if (_controller == null) return;

    if (oldWidget.recenterTrigger != widget.recenterTrigger &&
        _hasUserLocation) {
      _recenterOnUser();
      return;
    }

    final oldLocation = oldWidget.currentLocation;
    final newLocation = widget.currentLocation;

    final locationChanged = oldLocation?.latitude != newLocation?.latitude ||
        oldLocation?.longitude != newLocation?.longitude;

    final shouldFollow = widget.followUser == true &&
        _hasUserLocation &&
        (locationChanged ||
            oldWidget.followUser != widget.followUser ||
            oldWidget.hasCurrentLocation != widget.hasCurrentLocation);

    if (shouldFollow) {
      _followCurrentLocation();

      if (oldWidget.zoom != widget.zoom) {
        _moveCamera(
          gmaps.CameraUpdate.zoomTo(
            widget.zoom.toDouble(),
          ),
        );
      }

      return;
    }

    if (oldWidget.zoom != widget.zoom) {
      _moveCamera(
        gmaps.CameraUpdate.zoomTo(
          widget.zoom.toDouble(),
        ),
      );
    }

    if (oldWidget.center != widget.center && widget.followUser != true) {
      _moveCamera(
        gmaps.CameraUpdate.newLatLng(
          gmaps.LatLng(
            widget.center.latitude,
            widget.center.longitude,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final hazardList = widget.hazards ?? <HazardCollectionsRecord>[];

    final routePts = (widget.routeCoordinates ?? [])
        .map(
          (p) => gmaps.LatLng(
            p.latitude,
            p.longitude,
          ),
        )
        .toList();

    // Existing route line.
    final polylines = <gmaps.Polyline>{
      if (routePts.length >= 2)
        gmaps.Polyline(
          polylineId: const gmaps.PolylineId(
            'campus_walkway',
          ),
          points: routePts,
          color: const Color(0xFF3B82F6),
          width: 6,
          jointType: gmaps.JointType.round,
          startCap: gmaps.Cap.roundCap,
          endCap: gmaps.Cap.roundCap,
        ),
    };

    // Destination marker: custom BLUE pin.
    final markers = <gmaps.Marker>{};

    if (routePts.isNotEmpty && _destinationMarkerIcon != null) {
      markers.add(
        gmaps.Marker(
          markerId: const gmaps.MarkerId('destination'),
          position: routePts.last,
          icon: _destinationMarkerIcon!,
          infoWindow: const gmaps.InfoWindow(
            title: 'Destination',
          ),
        ),
      );
    }

    // Add a custom ORANGE marker for every active hazard.
    for (final hazard in hazardList) {
      final location = hazard.location;

      if (location == null ||
          !_isHazardActive(hazard, now) ||
          _hazardMarkerIcon == null) {
        continue;
      }

      final title = hazard.title?.trim().isNotEmpty == true
          ? hazard.title!
          : 'Reported Hazard';

      final expiration = _getExpirationTime(hazard);

      final snippet = [
        if (hazard.hazardType?.isNotEmpty == true) hazard.hazardType!,
        if (expiration != null) _formatRemainingTime(expiration),
      ].join(' • ');

      markers.add(
        gmaps.Marker(
          markerId: gmaps.MarkerId(
            'hazard_${hazard.reference.id}',
          ),
          position: gmaps.LatLng(
            location.latitude,
            location.longitude,
          ),
          icon: _hazardMarkerIcon!,
          infoWindow: gmaps.InfoWindow(
            title: title,
            snippet: snippet,
            onTap: () {
              _showHazardDetails(hazard);
            },
          ),
        ),
      );
    }

    // Existing GPS location circles.
    final circles = <gmaps.Circle>{};

    if (_hasUserLocation) {
      final userPosition = gmaps.LatLng(
        widget.currentLocation!.latitude,
        widget.currentLocation!.longitude,
      );

      circles.add(
        gmaps.Circle(
          circleId: const gmaps.CircleId(
            'user_location_halo',
          ),
          center: userPosition,
          radius: 15,
          fillColor: const Color(0x332196F3),
          strokeColor: const Color(0x662196F3),
          strokeWidth: 1,
          zIndex: 1,
        ),
      );

      circles.add(
        gmaps.Circle(
          circleId: const gmaps.CircleId(
            'user_location_dot',
          ),
          center: userPosition,
          radius: 4.5,
          fillColor: const Color(0xFF1A73E8),
          strokeColor: Colors.white,
          strokeWidth: 2,
          zIndex: 2,
        ),
      );
    }

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      child: gmaps.GoogleMap(
        initialCameraPosition: gmaps.CameraPosition(
          target: gmaps.LatLng(
            widget.center.latitude,
            widget.center.longitude,
          ),
          zoom: widget.zoom.toDouble(),
        ),
        mapType: _resolveMapType(widget.mapStyle),
        polylines: polylines,
        markers: markers,
        circles: circles,
        myLocationEnabled: !_hasUserLocation,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        onCameraMoveStarted: _handleCameraMoveStarted,
        onMapCreated: (controller) {
          _controller = controller;
          _followCurrentLocation();
        },
      ),
    );
  }
}
