import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../controllers/order_controller.dart';
import '../../models/order.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_colors.dart';
import '../widgets/app_snackbar.dart';

// Map with the rider and the home, and a card at the bottom.
// Note: the map points and the rider are fixed (demo), not live GPS.
class TrackOrderScreen extends StatelessWidget {
  final String orderNumber; // id of the order document

  const TrackOrderScreen({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    AppOrder? order = context.watch<OrderController>().byId(orderNumber);
    if (order == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
    }

    // three points in Lahore: home, corner of the road, rider
    LatLng home = const LatLng(31.5115, 74.3465);
    LatLng corner = const LatLng(31.5062, 74.3465);
    LatLng rider = const LatLng(31.5062, 74.3418);

    return Scaffold(
      body: Stack(
        children: [
          // 1. the map (OpenStreetMap)
          FlutterMap(
            options: MapOptions(
              initialCenter: const LatLng(31.5040, 74.3442),
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.apna_mart',
              ),
              // green line of the road
              PolylineLayer(
                polylines: [
                  Polyline(points: [rider, corner, home], strokeWidth: 5, color: AppColors.primary),
                ],
              ),
              // home pin and rider pin
              MarkerLayer(
                markers: [
                  Marker(point: home, width: 46, height: 46, child: mapPin(AppAssets.home, AppColors.primary)),
                  Marker(point: rider, width: 46, height: 46, child: mapPin(AppAssets.moped, AppColors.orange)),
                ],
              ),
            ],
          ),

          // 2. back button and order number on top
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Center(child: Image.asset(AppAssets.back, width: 21)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Text('Order ${order.code()}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. card at the bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: bottomCard(context, order),
          ),
        ],
      ),
    );
  }

  Widget mapPin(String icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Center(child: Image.asset(icon, width: 20, color: Colors.white)),
    );
  }

  Widget bottomCard(BuildContext context, AppOrder order) {
    List<String> stages = ['Placed', 'Packed', 'On the way', 'Delivered'];
    int doneStages = 3;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // small grey handle
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: AppColors.dotGrey, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Estimated arrival', style: TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
            const SizedBox(height: 2),
            Row(
              children: [
                const Text('18 min', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCE8F7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'On the way',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.blueText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // progress bar in 4 parts
            Row(
              children: [
                for (int i = 0; i < stages.length; i++)
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: i < doneStages ? AppColors.primary : const Color(0xFFDDD9CC),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          stages[i],
                          style: TextStyle(
                            fontSize: 9.5,
                            color: i < doneStages ? AppColors.textDark : AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // rider card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: AppColors.tileBread, shape: BoxShape.circle),
                    child: const Center(
                      child: Text('UH', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.orange)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Usman Hassan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        Text('Your delivery partner · 4.9 rating', style: TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      AppSnackbar.info(context, 'Calling Usman Hassan...');
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Image.asset(AppAssets.phone, width: 18, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(AppAssets.pin, width: 15, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delivering to ${order.addressLabel}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      Text(order.addressText, style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            InkWell(
              onTap: () {
                Navigator.pop(context); // go back to order details
              },
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 1.2),
                ),
                child: const Text('View order details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
