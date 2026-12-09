import 'package:flutter/foundation.dart';
import 'package:modaplus/widgets/user_session.dart';

import '../models/cart_item.dart';

import '../models/order.dart';
import '../models/plan_separe.dart';
import '../models/user_role.dart';

class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  UserSession? session;
  final List<PlanSepare> plans = [];
  final List<Order> orders = [];

  // ---------------- Sesión ----------------
  void startSession({
    required String name,
    required String email,
    required UserRole role,
    String phone = '',
    String address = '',
  }) {
    cart.clear();
    session = UserSession(
      name: name,
      email: email,
      role: role,
      phone: phone,
      address: address,
    );
    notifyListeners();
  }

  void endSession() {
    session = null;
    cart.clear();
    plans.clear();
    orders.clear();
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String phone,
    String? address,
    String? email,
  }) {
    if (session == null) return;
    session = session!.copyWith(
      name: name,
      phone: phone,
      address: address,
      email: email,
    );
    notifyListeners();
  }

  // ---------------- Plan separe ----------------
  int get activePlansCount => plans.where((p) => p.isActive).length;

  int get retainedAmount =>
      plans.where((p) => p.isActive).fold<int>(0, (s, p) => s + p.paid);

  void annulPlan(PlanSepare plan) {
    plan.annulNote = plan.annulOutcome;
    plan.status = PlanStatus.cancelled;
    notifyListeners();
  }

  // ---------------- Pedidos ----------------
  String nextOrderId() => 'PED-${1000 + orders.length + 1}';

  void addOrder(Order order) {
    orders.insert(0, order);
    notifyListeners();
  }

  void changeOrderStatus(Order order, OrderStatus status, {int? paid}) {
    if (!orders.contains(order) || !order.status.next.contains(status)) return;
    order.status = status;
    if (status == OrderStatus.paid) order.paid = order.total;
    if (status == OrderStatus.partial && paid != null) {
      order.paid = paid.clamp(0, order.total);
    }
    notifyListeners();
  }

  // ---------------- Carrito ----------------
  final List<CartItem> cart = [];

  int get cartCount => cart.fold<int>(0, (s, i) => s + i.quantity);
  int get cartTotal => cart.fold<int>(0, (s, i) => s + i.subtotal);

  void addToCart(CartItem item) {
    final index = cart.indexWhere((c) => c.sameLine(item));
    if (item.quantity <= 0 || item.product.stock <= 0) return;
    // El stock pertenece a la variante, no a la presentación de talla/color.
    // Evita repartir las mismas existencias entre varias líneas del carrito.
    final otherQuantity = cart
        .where(
          (c) =>
              c.variantId != null &&
              c.variantId == item.variantId &&
              !c.sameLine(item),
        )
        .fold<int>(0, (sum, c) => sum + c.quantity);
    final available = item.product.stock - otherQuantity;
    if (available <= 0) return;
    if (index >= 0) {
      final merged = cart[index].quantity + item.quantity;
      cart[index].quantity = merged > available ? available : merged;
    } else {
      item.quantity = item.quantity.clamp(1, available);
      cart.add(item);
    }
    notifyListeners();
  }

  void setCartQuantity(CartItem item, int quantity) {
    if (!cart.contains(item) || quantity < 1 || item.product.stock < 1) return;
    final otherQuantity = cart
        .where(
          (c) =>
              !identical(c, item) &&
              c.variantId != null &&
              c.variantId == item.variantId,
        )
        .fold<int>(0, (sum, c) => sum + c.quantity);
    final available = item.product.stock - otherQuantity;
    if (available < 1) return;
    item.quantity = quantity > available ? available : quantity;
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    cart.remove(item);
    notifyListeners();
  }

  /// Convierte el carrito en un pedido (queda visible para el administrador).
  Order placeOrder() {
    if (session == null) {
      throw StateError('Inicia sesión antes de solicitar un pedido');
    }
    if (cart.isEmpty) {
      throw StateError('El carrito está vacío');
    }
    if (cart.any((c) => c.quantity < 1 || c.quantity > c.product.stock)) {
      throw StateError('Revisa las cantidades disponibles');
    }
    final order = Order(
      id: nextOrderId(),
      clientName: session?.name ?? 'Cliente',
      clientEmail: session?.email ?? '',
      channel: 'App móvil',
      createdAt: DateTime.now(),
      items: cart
          .map(
            (c) => OrderItem(
              name: c.product.name,
              size: c.size,
              color: c.color.name,
              quantity: c.quantity,
              unitPrice: c.product.price,
            ),
          )
          .toList(),
    );
    orders.insert(0, order);
    cart.clear();
    notifyListeners();
    return order;
  }

  // ---------------- Datos de ejemplo ----------------
}
