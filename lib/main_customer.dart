import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/customer_app.dart';
import 'features/parcel/models/parcel_location.dart';
import 'features/orders/models/active_order.dart';
import 'features/orders/bloc/order_cubit.dart';
import 'features/food/bloc/cart_cubit.dart';
import 'shared/services/user_prefs.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  await Hive.initFlutter();
  await UserPrefs.init();
  Hive.registerAdapter(ParcelLocationAdapter());
  Hive.registerAdapter(ActiveOrderDataAdapter());
  final orderBox = await Hive.openBox('orders');

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => OrderCubit(orderBox)),
        BlocProvider(create: (_) => CartCubit()),
      ],
      child: const GodropCustomerApp(),
    ),
  );
}
