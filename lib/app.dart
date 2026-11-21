
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:relooka/core/app_routes.dart';
import 'package:relooka/core/app_theme.dart';
import 'package:relooka/providers/cart_provider.dart';
import 'package:relooka/providers/listing_provider.dart';
import 'package:relooka/providers/order_provider.dart';
import 'package:relooka/providers/zoom_provider.dart';
import 'package:relooka/services/auth_service.dart';
import 'package:relooka/services/product_service.dart';

class ReLookaApp extends StatelessWidget {
  const ReLookaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ListingProvider()),
        ChangeNotifierProvider(create: (_) => ZoomProvider()),
        Provider(create: (_) => ProductService()),
      ],
      child: Consumer<ZoomProvider>(
        builder: (context, zoomProvider, _) {
          return MaterialApp(
            title: 'ReLooka',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final scale = zoomProvider.zoom;

              final logicalSize = Size(
                media.size.width / scale,
                media.size.height / scale,
              );

              return ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: logicalSize.width,
                  maxWidth: logicalSize.width,
                  minHeight: logicalSize.height,
                  maxHeight: logicalSize.height,
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: logicalSize.width,
                      height: logicalSize.height,
                      child: MediaQuery(
                        data: media.copyWith(size: logicalSize),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
