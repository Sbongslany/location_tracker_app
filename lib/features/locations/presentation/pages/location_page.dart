
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:synchronized/synchronized.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/toast_utils.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../data/models/location_model.dart';
import '../../domain/entities/location_entity.dart';
import '../bloc/location_bloc.dart';
import '../bloc/location_event.dart';
import '../bloc/location_state.dart';
import '../widgets/location_detail_Item.dart';
import '../widgets/status_card.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  Position? _currentPosition;
  DateTime? _lastUpdateTime;
  bool _isTracking = false;
  bool _isConnected = true;
  bool _isWebSocketConnected = false;
  StreamSubscription<Position>? _positionStream;
  WebSocketChannel? _webSocketChannel;
  Timer? _locationUpdateTimer;
  int? _userId;
  bool _showUpdateIndicator = false;
  bool _isUpdating = false; // Indicates if a fetch/send operation is in progress
  bool _isStopping = false; // Indicates if tracking is in the process of stopping
  final Lock _trackingLock = Lock();

  final DioClient _dioClient = GetIt.instance<DioClient>();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _loadUserId();
    await _checkConnection();
    // After initialization, if not tracking, try to get a last known position
    if (!_isTracking) {
      _getInitialOrLastKnownPosition();
    }
  }

  Future<void> _getInitialOrLastKnownPosition() async {
    try {
      final position = await Geolocator.getLastKnownPosition();
      if (mounted && position != null) {
        setState(() {
          _currentPosition = position;
          _lastUpdateTime = DateTime.now(); // Or position.timestamp if available and reliable
        });
      }
    } catch (e) {
      print('Failed to get last known position: $e');

    }
  }


  @override
  void dispose() {
    _stopTracking(dispose: true);
    _webSocketChannel?.sink.close();
    super.dispose();
  }

  Future<void> _loadUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);

      if (token == null) {
        if (mounted) {
          ToastUtils.showError('No authentication token found. Redirecting to login.');
          context.go('/login');
        }
        return;
      }

      final parts = token.split('.');
      if (parts.length != 3) {
        ToastUtils.showError('Invalid token format');
        return;
      }

      final payload = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1])),
          ));

      final userId = int.tryParse(payload['user_id'].toString());
      if (userId == null) {
        ToastUtils.showError('Invalid user ID in token');
        return;
      }

      if (mounted) {
        setState(() => _userId = userId);
      }
      _initWebSocket(token);
    } catch (e) {
      if (mounted) {
        ToastUtils.showError('Failed to parse token: $e');
      }
    }
  }

  void _initWebSocket(String token) {
    try {
      final wsUrl = Uri.parse('${AppConstants.websocketEndpoint}?token=$token');
      _webSocketChannel = WebSocketChannel.connect(wsUrl)
        ..stream.listen(
              (data) => _handleWebSocketMessage(data),
          onError: (error) => _handleWebSocketError(error),
          onDone: () => _handleWebSocketDisconnect(),
        );

      if (mounted) {
        setState(() => _isWebSocketConnected = true);
      }
    } catch (e) {
      _handleWebSocketError(e);
    }
  }

  void _handleWebSocketMessage(dynamic data) {
    try {
      final response = jsonDecode(data);
      if (response['message'] != null) {
        ToastUtils.showSuccess(response['message']);
      } else if (response['error'] != null) {
        ToastUtils.showError(response['error']);
      }
    } catch (e) {
      ToastUtils.showError('Failed to parse WebSocket message: $e');
    }
  }

  void _handleWebSocketError(dynamic error) {
    if (mounted) {
      setState(() => _isWebSocketConnected = false);
    }
    ToastUtils.showError('WebSocket error: $error');
  }

  void _handleWebSocketDisconnect() {
    if (mounted) {
      setState(() => _isWebSocketConnected = false);
    }
    ToastUtils.showInfo('WebSocket disconnected');
  }

  Future<void> _checkConnection() async {
    try {
      final response = await _dioClient.dio.get(AppConstants.locationsEndpoint);
      if (mounted) {
        setState(() => _isConnected = response.statusCode == 200);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isConnected = false);
      }
      ToastUtils.showError('Network error: $e');
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ToastUtils.showError('Please enable location services from your device settings.');
        await Geolocator.openLocationSettings(); // Offer to open settings
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ToastUtils.showError('Location permissions are denied. Cannot track location.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ToastUtils.showError('Location permissions are permanently denied. Please enable from app settings.');
        await Geolocator.openAppSettings(); // Offer to open app settings
        return;
      }

      await _startLocationTracking();
    } catch (e) {
      ToastUtils.showError('Permission request failed: $e');
    }
  }

  Future<void> _startLocationTracking() async {
    await _trackingLock.synchronized(() async {
      if (_isTracking || _isStopping) return;

      if (_userId == null) {
        ToastUtils.showError('User not authenticated. Please log in.');
        if (mounted) {
          context.go('/login');
        }
        return;
      }

      try {
        if (mounted) {
          setState(() {
            _isTracking = true;
            _isStopping = false;
            _isUpdating = true; // Indicate that we are starting to get location
          });
        }

        context.read<LocationBloc>().add(StartTrackingEvent());

        _positionStream = Geolocator.getPositionStream(
          // locationSettings: locationSettings,
        ).listen(
              (Position position) => _handleNewPosition(position, fromStream: true),
          onError: (e) => ToastUtils.showError('Location stream error: $e'),
          cancelOnError: false,
        );

        // Get initial position immediately
        await _getCurrentPosition(initial: true);

        // Timer for periodic updates, which will now also get the latest position
        _locationUpdateTimer = Timer.periodic(
          const Duration(seconds: 10), // Update every 10 seconds
              (_) => _sendPeriodicUpdate(),
        );

      } catch (e) {
        _handleTrackingError('Failed to start tracking', e);
      } finally {
        if (mounted) {
          setState(() => _isUpdating = false); // Done with initial location fetch
        }
      }
    });
  }

  Future<void> _getCurrentPosition({bool initial = false}) async {
    if (!_isTracking || _isStopping) return;

    try {
      if (mounted) {
        setState(() => _isUpdating = true); // Indicate fetch in progress
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );

      print('DEBUG: _getCurrentPosition fetched: Lat: ${position.latitude}, Lng: ${position.longitude}');

      if (mounted && _isTracking && !_isStopping) {
        setState(() {
          _currentPosition = position;
          _lastUpdateTime = DateTime.now();
        });
        await _sendLocationUpdate(position, DateTime.now());
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.showError('Failed to get current position: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false); // Done with fetch
      }
    }
  }

  void _handleNewPosition(Position position, {bool fromStream = false}) async {
    if (!_isTracking || _isStopping) return;

    print('DEBUG: _handleNewPosition ${fromStream ? "(from stream)" : ""}: Lat: ${position.latitude}, Lng: ${position.longitude}');

    if (mounted) {
      setState(() {
        _currentPosition = position;
        _lastUpdateTime = DateTime.now();
        _isUpdating = true; // Indicate update is in progress
      });
    }

    await _sendLocationUpdate(position, DateTime.now());

    if (mounted) {
      setState(() => _isUpdating = false); // Done with update
    }
  }

  Future<void> _sendPeriodicUpdate() async {
    if (!_isTracking || _isStopping) return;

    // IMPORTANT: Fetch the *latest* position for periodic updates
    // This ensures coordinates update even if distanceFilter is high
    await _getCurrentPosition(); // This will fetch, update _currentPosition, and send
  }

  Future<void> _stopTracking({bool dispose = false}) async {
    await _trackingLock.synchronized(() async {
      if (!_isTracking && !dispose) return; // Only return if not tracking and not disposing
      if (_isStopping && !dispose) return; // Prevent re-entry if already stopping

      if (mounted && !dispose) {
        setState(() => _isStopping = true); // Show loading only when stopping manually
      }

      try {
        await _positionStream?.cancel();
        _positionStream = null;

        _locationUpdateTimer?.cancel();
        _locationUpdateTimer = null;

        // Send a final update when stopping, if a position is available
        if (_currentPosition != null && !dispose) {
          await _sendLocationUpdate(_currentPosition!, DateTime.now());
        }

        if (mounted) {
          setState(() {
            _isTracking = false;
            _isStopping = false;
            if (dispose) {
              _currentPosition = null; // Clear position only on full dispose
              _lastUpdateTime = null;
            }
          });
        }
      } catch (e) {
        _handleTrackingError('Failed to stop tracking', e);
      }
    });
  }

  void _handleTrackingError(String message, dynamic error) {
    if (mounted) {
      setState(() => _isStopping = false);
      ToastUtils.showError('$message: $error');
    }
  }

  Future<void> _sendLocationUpdate(Position position, DateTime timestamp) async {
    if (_userId == null || !_isTracking || _isStopping) return;

    final location = LocationEntity(
      userId: _userId!,
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: timestamp.toIso8601String(),
    );

    try {
      if (_isWebSocketConnected && _webSocketChannel != null) {
        _webSocketChannel!.sink.add(jsonEncode(LocationModel.fromEntity(location).toJson()));
      } else {
        context.read<LocationBloc>().add(SendLocationEvent(location));
      }

      _showUpdateFlash();
    } catch (e) {
      if (mounted) {
        ToastUtils.showError('Failed to send location: $e');
      }
    }
  }

  void _showUpdateFlash() {
    if (!mounted) return;

    setState(() => _showUpdateIndicator = true);
    Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _showUpdateIndicator = false);
      }
    });
  }

  void _fetchLocationHistory() {
    context.read<LocationBloc>().add(FetchLocationHistoryEvent());
  }

  void _showLocationHistoryDialog(List<LocationEntity> locations) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            minHeight: MediaQuery.of(context).size.height * 0.3, // Minimum height for smaller lists
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Location History',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary, // Use primary color
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: locations.isEmpty
                    ? Center(
                  child: Text(
                    'No location history found.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                  ),
                )
                    : ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: locations.length,
                  itemBuilder: (context, index) {
                    final location = locations[index];
                    return Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                            foregroundColor: Theme.of(context).colorScheme.secondary,
                            child: Text(
                              (index + 1).toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            DateFormat('MMM dd, yyyy - hh:mm:ss')
                                .format(DateTime.parse(location.timestamp).toLocal()),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        if (index < locations.length - 1)
                          const Divider(indent: 72, height: 1), // Aligned with ListTile content
                      ],
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'CLOSE',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // _refreshLocation now simply calls _getCurrentPosition to get the latest coordinates.
  Future<void> _refreshLocation() async {
    if (!_isTracking) {
      ToastUtils.showInfo('Start tracking first to refresh location.');
      return;
    }
    await _getCurrentPosition();
  }

  void _handleLogout() {
    _stopTracking();
    context.read<AuthBloc>().add(LogoutEvent());
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationBloc, LocationState>(
      listener: (context, state) {
        if (state is LocationError) {
          ToastUtils.showError(state.message);
        } else if (state is LocationHistoryLoaded) {
          _showLocationHistoryDialog(state.locations);
        } else if (state is LocationUpdated && mounted) {
          // This listener updates _isConnected based on successful API send
          // and updates _lastUpdateTime from the server's timestamp if applicable.
          setState(() {
            _isConnected = true;
            _lastUpdateTime = DateTime.parse(state.location.timestamp);
          });
          _showUpdateFlash();
        }
      },
      builder: (context, state) {
        final textTheme = Theme.of(context).textTheme;
        final colorScheme = Theme.of(context).colorScheme;

        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                title: const Text('Location Tracker'),
                centerTitle: true,
                actions: [
                  if (_isTracking && !_isStopping) // Only show refresh if tracking is active
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _isUpdating ? null : _refreshLocation, // Disable if already updating
                      tooltip: 'Refresh Location',
                    ),
                  Icon(
                    _isConnected ? Icons.cloud_done : Icons.cloud_off,
                    color: _isConnected ? AppColors.success : AppColors.error,
                    semanticLabel: _isConnected ? 'Network Connected' : 'Network Disconnected',
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: _handleLogout,
                    tooltip: 'Logout',
                  ),
                  const SizedBox(width: 8), // Padding on the right
                ],
              ),
              body: _isStopping
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Stopping tracking...', style: TextStyle(fontSize: 16)),
                  ],
                ),
              )
                  : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status Cards
                    Row(
                      children: [
                        Expanded(
                          child: StatusCard(
                            icon: _isConnected ? Icons.wifi : Icons.wifi_off,
                            title: 'Network',
                            status: _isConnected ? 'Connected' : 'Disconnected',
                            color: _isConnected ? AppColors.success : AppColors.error,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatusCard(
                            icon: _isWebSocketConnected ? Icons.link : Icons.link_off,
                            title: 'WebSocket',
                            status: _isWebSocketConnected ? 'Connected' : 'Disconnected',
                            color: _isWebSocketConnected ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Current Location Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined, // More modern icon
                                  color: colorScheme.primary,
                                  size: 28,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Current Location',
                                  style: textTheme.titleLarge?.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                if (_isUpdating) ...[
                                  const SizedBox(width: 8),
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary), // A bit more vibrant
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const Divider(height: 24, thickness: 1), // Modern divider

                            // Location Details
                            if (_isTracking && _currentPosition == null && _isUpdating)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: Text(
                                    'Fetching initial location...',
                                    style: textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, color: colorScheme.onSurface.withOpacity(0.7)),
                                  ),
                                ),
                              )
                            else if (_currentPosition != null) ...[
                              LocationDetailItem(
                                icon: Icons.map_outlined, // More generic map icon
                                label: 'Latitude',
                                value: _currentPosition!.latitude.toStringAsFixed(6),
                                isUpdating: _isUpdating,
                              ),
                              LocationDetailItem(
                                icon: Icons.map_outlined, // Consistent icon
                                label: 'Longitude',
                                value: _currentPosition!.longitude.toStringAsFixed(6),
                                isUpdating: _isUpdating,
                              ),
                              LocationDetailItem(
                                icon: Icons.gps_fixed, // GPS specific
                                label: 'Accuracy',
                                value: '${_currentPosition!.accuracy?.toStringAsFixed(2) ?? 'N/A'} meters',
                                isUpdating: _isUpdating,
                              ),
                            ] else
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: Text(
                                    'No location data available. Start tracking to begin.',
                                    style: textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, color: colorScheme.onSurface.withOpacity(0.7)),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Last Updated Indicator
                    if (_lastUpdateTime != null)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: _isUpdating ? AppColors.secondary.withOpacity(0.1) : Colors.transparent, // Animated background
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isUpdating ? AppColors.secondary.withOpacity(0.3) : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.access_time, size: 20, color: colorScheme.onSurface.withOpacity(0.7)),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Last update received:',
                                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
                                ),
                                Text(
                                  DateFormat('MMM dd, yyyy - hh:mm:ss')
                                      .format(_lastUpdateTime!.toLocal()),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.primary, // Use primary color for highlight
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 32),

                    // Action Buttons
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _isStopping || (_isTracking && _isUpdating)
                                ? null // Disable if stopping or currently fetching/sending
                                : (_isTracking ? _stopTracking : _requestLocationPermission),
                            child: _isStopping
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                                : Text(
                              _isTracking ? 'STOP TRACKING' : 'START TRACKING',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _fetchLocationHistory,
                            child: const Text('VIEW HISTORY'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Global Update Flash Overlay
            if (_showUpdateIndicator)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    color: AppColors.secondary.withOpacity(0.1),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}