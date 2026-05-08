import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'service_locator.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/business_profile/presentation/bloc/business_profile_bloc.dart';
import '../../features/inventory/presentation/bloc/inventory_bloc.dart';
import '../../features/pos/presentation/bloc/cart_bloc.dart';
import '../../features/pos/presentation/bloc/sales_bloc.dart';
import '../../features/returns/presentation/bloc/return_bloc.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider(
          create: (context) => sl<BusinessProfileBloc>(),
        ),
        BlocProvider(
          create: (context) => sl<InventoryBloc>(),
        ),
        BlocProvider(
          create: (context) => sl<ReturnBloc>(),
        ),
        BlocProvider(
          create: (context) => sl<CartBloc>(),
        ),
        BlocProvider(
          create: (context) => sl<SalesBloc>(),
        ),
      ],
      child: child,
    );
  }
}
