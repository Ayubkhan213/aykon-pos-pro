import 'package:intl/intl.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../../../../core/constants/db_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/pos_local_datasource.dart';
import '../models/order_model.dart';
import '../models/customer_model.dart';
import '../../domain/entities/customer.dart';

class POSRepositoryImpl implements POSRepository {
  final POSLocalDataSource localDataSource;

  POSRepositoryImpl({required this.localDataSource});

  @override
  Future<int> saveOrder(Order order) async {
    final model = OrderModel(
      businessId: order.businessId,
      customerId: order.customerId,
      orderNumber: order.orderNumber,
      orderType: order.orderType,
      subtotal: order.subtotal,
      taxAmount: order.taxAmount,
      discountAmount: order.discountAmount,
      transportCharge: order.transportCharge,
      totalAmount: order.totalAmount,
      paidAmount: order.paidAmount,
      outstanding: order.outstanding,
      status: order.status,
      notes: order.notes,
      saleDate: order.saleDate,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
      items: order.items,
    );
    return await localDataSource.saveOrder(model);
  }

  @override
  Future<List<Order>> getOrders(String businessId, {String? status}) async {
    return await localDataSource.getOrders(businessId, status: status);
  }

  @override
  Future<Order?> getOrderById(int orderId) async {
    return await localDataSource.getOrderById(orderId);
  }

  @override
  Future<void> addPayment(OrderPayment payment) async {
    final model = OrderPaymentModel(
      orderId: payment.orderId,
      paymentMethod: payment.paymentMethod,
      paymentStatus: payment.paymentStatus,
      paidAmount: payment.paidAmount,
      transactionRef: payment.transactionRef,
      paymentDate: payment.paymentDate,
      createdAt: payment.createdAt,
    );
    await localDataSource.addPayment(model);
  }

  @override
  Future<List<OrderPayment>> getOrderPayments(int orderId) async {
    return await localDataSource.getOrderPayments(orderId);
  }

  @override
  Future<void> revertOrder(int orderId, String businessId) async {
    await localDataSource.revertOrder(orderId, businessId);
  }

  @override
  Future<Map<String, dynamic>> getAnalytics(String businessId, String filter) async {
    return await localDataSource.getAnalytics(businessId, filter);
  }

  // Customers
  @override
  Future<int> saveCustomer(Customer customer) async {
    final model = CustomerModel(
      id: customer.id,
      businessId: customer.businessId,
      name: customer.name,
      phone: customer.phone,
      address: customer.address,
      notes: customer.notes,
      totalSpent: customer.totalSpent,
      totalOrders: customer.totalOrders,
      isActive: customer.isActive,
      createdAt: customer.createdAt,
      updatedAt: customer.updatedAt,
    );
    return await localDataSource.saveCustomer(model);
  }

  @override
  Future<List<Customer>> getCustomers(String businessId) async {
    return await localDataSource.getCustomers(businessId);
  }

  @override
  Future<Customer?> getCustomerById(int customerId) async {
    return await localDataSource.getCustomerById(customerId);
  }

  @override
  Future<List<Customer>> searchCustomers(String businessId, String query) async {
    return await localDataSource.searchCustomers(businessId, query);
  }
}
