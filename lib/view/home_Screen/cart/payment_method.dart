import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/view/home_Screen/bottom_nav_screen.dart';
import 'package:emart_app/view/home_Screen/cart/component/cart_controller.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentMehtods extends StatefulWidget {
  const PaymentMehtods({super.key});

  @override
  State<PaymentMehtods> createState() => _PaymentMehtodsState();
}

class _PaymentMehtodsState extends State<PaymentMehtods> {
  final Razorpay _razorpay = Razorpay();
  final CartController controller = Get.find<CartController>();

  static const _methodSubtitles = [
    'Fast & secure PayPal checkout',
    'Credit / Debit card & UPI via Razorpay',
    'Pay with cash when your order arrives',
  ];

  @override
  void initState() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    super.initState();
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await _completeOrder();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    controller.placingOrder(false);
    if (!mounted) return;
    VxToast.show(
      context,
      msg: response.message ?? 'Payment cancelled or failed',
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    VxToast.show(context, msg: 'Wallet selected: ${response.walletName ?? ''}');
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _completeOrder() async {
    await controller.addPalceOrder(
      orderPaymentMethod: paymentMethods[controller.paymentIndex.value],
      totalAmount: controller.totalP.value,
    );
    await controller.clearCart();
    if (!mounted) return;
    VxToast.show(context, msg: 'Order Placed Successfully');
    Get.offAll(() => BottomNavScreen());
  }

  Future<void> _placeOrder() async {
    final selectedMethod = paymentMethods[controller.paymentIndex.value];

    // Skip Razorpay completely for Cash on Delivery.
    if (selectedMethod == cod) {
      await _completeOrder();
      return;
    }

    final amountInPaise =
        (controller.totalP.value > 0 ? controller.totalP.value : 1) * 100;

    final options = {
      'key': 'rzp_test_41Sz88y9Lm3BB6',
      'amount': amountInPaise,
      'currency': 'INR',
      'name': 'UrbanCart',
      'description': 'Order Payment',
      'retry': {'enabled': true, 'max_count': 1},
      'prefill': {
        'contact': controller.phoneController.text.isNotEmpty
            ? controller.phoneController.text
            : '7589562359',
        'email': currentUser?.email ?? 'urbanCart@gmail.com',
      },
    };

    try {
      controller.placingOrder(true);
      _razorpay.open(options);
    } catch (e) {
      controller.placingOrder(false);
      if (mounted) {
        VxToast.show(context, msg: 'Could not open payment gateway');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final thumbBg = isDark ? const Color(0xFF232834) : const Color(0xFFF3EFEA);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Material(
                    color: colorScheme.surfaceContainerLowest,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Get.back(),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: const Icon(LucideIcons.arrowLeft, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Checkout',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          'Payment Method',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'Step 2 of 2',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Payment options list + order summary
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Column(
                        children: List.generate(paymentMethods.length, (index) {
                          final isSelected =
                              controller.paymentIndex.value == index;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: colorScheme.surfaceContainerLowest,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.xl),
                              child: InkWell(
                                onTap: () =>
                                    controller.chnagePaymentIndex(index),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.xl),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.xl),
                                    border: Border.all(
                                      color: isSelected
                                          ? colorScheme.primary
                                          : colorScheme.outlineVariant,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 68,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: thumbBg,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Image.asset(
                                          paymentMethodsList[index],
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              paymentMethods[index],
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _methodSubtitles[index],
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isSelected
                                              ? colorScheme.primary
                                              : Colors.transparent,
                                          border: Border.all(
                                            color: isSelected
                                                ? colorScheme.primary
                                                : colorScheme.outlineVariant,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: isSelected
                                            ? const Icon(
                                                LucideIcons.check,
                                                size: 14,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                                .animate(
                                  delay: Duration(milliseconds: index * 45),
                                )
                                .fadeIn(duration: 240.ms)
                                .slideY(begin: 0.04, end: 0),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Order Summary Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.darkNavy,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: const Icon(
                              LucideIcons.shieldCheck,
                              color: AppTheme.brandSecondary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order Total',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                                Obx(
                                  () => Text(
                                    '₹${controller.totalP.value}',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            controller.cityController.text.isNotEmpty
                                ? controller.cityController.text
                                : 'Home Delivery',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Place Order Button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Obx(
                () => ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  onPressed:
                      controller.placingOrder.value ? null : _placeOrder,
                  icon: controller.placingOrder.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons.check, size: 18),
                  label: Text(
                    controller.placingOrder.value
                        ? 'Placing Order...'
                        : 'Place Order',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
