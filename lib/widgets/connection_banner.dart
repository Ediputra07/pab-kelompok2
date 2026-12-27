import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_language.dart';

class ConnectionBanner extends StatefulWidget {
  const ConnectionBanner({super.key, required this.child, this.status});
  final Widget child;
  final Stream<bool>? status;

  @override
  State<ConnectionBanner> createState() => _ConnectionBannerState();
}

class _ConnectionBannerState extends State<ConnectionBanner> {
  static const _channel = EventChannel('mondex/network');
  late final _status =
      widget.status ??
      _channel.receiveBroadcastStream().cast<bool>().distinct();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _status,
      builder: (context, snapshot) {
        final offline = snapshot.data == false;
        return Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: offline
                  ? Material(
                      color: const Color(0xFF172554),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.wifi_off_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  context.tr(
                                    'Kamu sedang offline. Data tersimpan tetap bisa dibuka.',
                                    'Offline. Saved data is still available.',
                                  ),

                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: offline,
                child: widget.child,
              ),
            ),
          ],
        );
      },
    );
  }
}
