// // ════════════════════════════════════════════════════════════════
// //  PriceEngine — all pricing calculations in one place.
// //
// //  STOCK-IN FLOW:
// //    1. Enter cost_price (per unit/sqft from supplier)
// //    2. Enter transport_cost_total (full delivery cost)
// //    3. Enter quantity (sqft or units)
// //    4. App computes: transport_per_unit, true_cost, floor_price
// //    5. Shopkeeper sets: batch_min_sale_price, batch_max_sale_price
// //
// //  SALE FLOW:
// //    1. Load FIFO batch → read floor, min, max
// //    2. Show 4 price tiers between min and max
// //    3. Shopkeeper picks tier or types custom price
// //    4. App checks price vs floor and min → shows warning if needed
// //    5. line_profit = (unit_price − true_cost) × quantity
// //    6. price_status = 'profit' | 'break_even' | 'loss'
// // ════════════════════════════════════════════════════════════════

// enum PriceStatus { profit, breakEven, loss }

// class StockInCosts {
//   final double costPrice;
//   final double transportCostTotal;
//   final double quantity;
//   final double transportPerUnit;
//   final double trueCostPerUnit;
//   final double floorPrice;

//   const StockInCosts._({
//     required this.costPrice,
//     required this.transportCostTotal,
//     required this.quantity,
//     required this.transportPerUnit,
//     required this.trueCostPerUnit,
//     required this.floorPrice,
//   });

//   factory StockInCosts.calculate({
//     required double costPrice,
//     required double transportCostTotal,
//     required double quantity,
//   }) {
//     assert(quantity > 0, 'quantity must be > 0');
//     final tpu = _r2(transportCostTotal / quantity);
//     final true_ = _r2(costPrice + tpu);
//     return StockInCosts._(
//       costPrice: costPrice,
//       transportCostTotal: transportCostTotal,
//       quantity: quantity,
//       transportPerUnit: tpu,
//       trueCostPerUnit: true_,
//       floorPrice: true_, // floor = true cost
//     );
//   }

//   // Suggested default price range (shopkeeper can override):
//   //   min = floor + 10% margin  (just above cost — ensure some profit)
//   //   max = floor + 40% margin  (healthy target)
//   double get suggestedMin => _r2(floorPrice * 1.10);
//   double get suggestedMax => _r2(floorPrice * 1.40);

//   Map<String, double> toDbMap() => {
//     'transport_per_unit': transportPerUnit,
//     'true_cost_per_unit': trueCostPerUnit,
//     'floor_price': floorPrice,
//   };
// }

// class PriceTier {
//   final double price;
//   final PriceStatus status;
//   final double profit; // profit per unit at this tier
//   final double marginPct; // profit as % of cost

//   const PriceTier({
//     required this.price,
//     required this.status,
//     required this.profit,
//     required this.marginPct,
//   });

//   // Color code for UI — use these to decide chip color
//   // loss        → red background
//   // break_even  → amber background
//   // profit      → green background (darker at higher tiers)
// }

// class PriceEngine {
//   PriceEngine._();

//   // ── Generate 4 price tiers ──────────────────────────────────
//   // Call with the current FIFO batch's min/max sale prices.
//   // Returns 4 tiers sorted low → high.
//   // If min==max, returns a single tier.
//   static List<PriceTier> generateTiers({
//     required double batchMinSalePrice,
//     required double batchMaxSalePrice,
//     required double trueCostPerUnit,
//   }) {
//     if (batchMaxSalePrice <= batchMinSalePrice) {
//       return [_tier(batchMinSalePrice, trueCostPerUnit)];
//     }
//     final spread = batchMaxSalePrice - batchMinSalePrice;
//     return [
//       _tier(batchMinSalePrice, trueCostPerUnit),
//       _tier(batchMinSalePrice + spread * 0.33, trueCostPerUnit),
//       _tier(batchMinSalePrice + spread * 0.67, trueCostPerUnit),
//       _tier(batchMaxSalePrice, trueCostPerUnit),
//     ];
//   }

//   static PriceTier _tier(double price, double cost) {
//     price = _r2(price);
//     final profit = _r2(price - cost);
//     final margin = cost > 0 ? _r2((profit / cost) * 100) : 0.0;
//     return PriceTier(
//       price: price,
//       status: _status(price, cost),
//       profit: profit,
//       marginPct: margin,
//     );
//   }

//   // ── Evaluate any custom price entered by shopkeeper ─────────
//   static PriceTier evaluateCustomPrice({
//     required double customPrice,
//     required double trueCostPerUnit,
//   }) => _tier(customPrice, trueCostPerUnit);

//   // ── Determine price status ──────────────────────────────────
//   static PriceStatus _status(double price, double cost) {
//     if (price < cost) return PriceStatus.loss;
//     if (price == cost) return PriceStatus.breakEven;
//     return PriceStatus.profit;
//   }

//   // ── Calculate line totals for an order item ─────────────────
//   static OrderItemCalculation calcOrderItem({
//     required double unitPrice,
//     required double quantity,
//     required double trueCostPerUnit,
//     required double floorPrice,
//   }) {
//     final lineTotal = _r2(unitPrice * quantity);
//     final lineCost = _r2(trueCostPerUnit * quantity);
//     final lineProfit = _r2(lineTotal - lineCost);
//     return OrderItemCalculation(
//       unitPrice: unitPrice,
//       quantity: quantity,
//       lineTotal: lineTotal,
//       lineCost: lineCost,
//       lineProfit: lineProfit,
//       priceStatus: _status(unitPrice, trueCostPerUnit),
//       floorPriceSnapshot: floorPrice,
//       costPriceSnapshot: trueCostPerUnit,
//     );
//   }

//   // ── Carpet sq ft from roll ──────────────────────────────────
//   // 1 m² = 10.7639 sq ft
//   static double rollToSqft(double rollLengthM, double carpetWidthM) =>
//       _r2(rollLengthM * carpetWidthM * 10.7639);

//   // ── Room area calculation ───────────────────────────────────
//   // Returns sqft for one room in meters
//   static double roomSqft(double lengthM, double widthM) =>
//       _r2(lengthM * widthM * 10.7639);

//   // ── Multi-room total with waste ─────────────────────────────
//   static CarpetAreaResult calcCarpetArea({
//     required List<RoomMeasurement> rooms,
//     List<RoomMeasurement> cutouts = const [],
//     required double wastePercent,
//   }) {
//     final roomTotal = rooms.fold(
//       0.0,
//       (s, r) => s + roomSqft(r.lengthM, r.widthM),
//     );
//     final cutTotal = cutouts.fold(
//       0.0,
//       (s, c) => s + roomSqft(c.lengthM, c.widthM),
//     );
//     final netSqft = _r2((roomTotal - cutTotal).clamp(0, double.infinity));
//     final wasteSqft = _r2(netSqft * wastePercent / 100);
//     final totalSqft = _r2(netSqft + wasteSqft);
//     return CarpetAreaResult(
//       netSqft: netSqft,
//       wasteSqft: wasteSqft,
//       totalSqft: totalSqft,
//     );
//   }

//   static double _r2(double v) => double.parse(v.toStringAsFixed(2));
// }

// // ── Supporting data classes ──────────────────────────────────

// class RoomMeasurement {
//   final String label;
//   final double lengthM;
//   final double widthM;
//   const RoomMeasurement({
//     required this.label,
//     required this.lengthM,
//     required this.widthM,
//   });
//   Map<String, dynamic> toJson() => {
//     'label': label,
//     'length_m': lengthM,
//     'width_m': widthM,
//     'sqft': PriceEngine.roomSqft(lengthM, widthM),
//   };
// }

// class CarpetAreaResult {
//   final double netSqft;
//   final double wasteSqft;
//   final double totalSqft;
//   const CarpetAreaResult({
//     required this.netSqft,
//     required this.wasteSqft,
//     required this.totalSqft,
//   });
// }

// class OrderItemCalculation {
//   final double unitPrice;
//   final double quantity;
//   final double lineTotal;
//   final double lineCost;
//   final double lineProfit;
//   final PriceStatus priceStatus;
//   final double floorPriceSnapshot;
//   final double costPriceSnapshot;

//   const OrderItemCalculation({
//     required this.unitPrice,
//     required this.quantity,
//     required this.lineTotal,
//     required this.lineCost,
//     required this.lineProfit,
//     required this.priceStatus,
//     required this.floorPriceSnapshot,
//     required this.costPriceSnapshot,
//   });

//   String get priceStatusString => switch (priceStatus) {
//     PriceStatus.profit => 'profit',
//     PriceStatus.breakEven => 'break_even',
//     PriceStatus.loss => 'loss',
//   };

//   // True if the shopkeeper should see a warning before confirming
//   bool get needsWarning =>
//       priceStatus == PriceStatus.loss || priceStatus == PriceStatus.breakEven;
// }
