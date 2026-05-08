import 'package:equatable/equatable.dart';
import '../../domain/entities/customer.dart';

abstract class CustomerEvent extends Equatable {
  const CustomerEvent();
  @override
  List<Object?> get props => [];
}

class LoadCustomers extends CustomerEvent {
  final String businessId;
  const LoadCustomers(this.businessId);
  @override
  List<Object?> get props => [businessId];
}

class SearchCustomers extends CustomerEvent {
  final String businessId;
  final String query;
  const SearchCustomers(this.businessId, this.query);
  @override
  List<Object?> get props => [businessId, query];
}

class AddCustomer extends CustomerEvent {
  final Customer customer;
  const AddCustomer(this.customer);
  @override
  List<Object?> get props => [customer];
}
