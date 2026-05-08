import '../entities/order.dart';
import '../entities/customer.dart';

abstract class POSRepository {
  Future<int> saveOrder(Order order);
  Future<List<Order>> getOrders(String businessId, {String? status});
  Future<Order?> getOrderById(int orderId);
  Future<void> addPayment(OrderPayment payment);
  Future<List<OrderPayment>> getOrderPayments(int orderId);
  Future<void> revertOrder(int orderId, String businessId);
  Future<Map<String, dynamic>> getAnalytics(String businessId, String filter);
  
  // Customers
  Future<int> saveCustomer(Customer customer);
  Future<List<Customer>> getCustomers(String businessId);
  Future<Customer?> getCustomerById(int customerId);
  Future<List<Customer>> searchCustomers(String businessId, String query);
}
