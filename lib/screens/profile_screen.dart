
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:relooka/core/app_colors.dart';
import 'package:relooka/core/app_routes.dart';
import 'package:relooka/core/app_theme.dart';
import 'package:relooka/models/listing_model.dart';
import 'package:relooka/models/order_model.dart';
import 'package:relooka/models/product_model.dart';
import 'package:relooka/models/user_model.dart';
import 'package:relooka/providers/cart_provider.dart';
import 'package:relooka/providers/listing_provider.dart';
import 'package:relooka/providers/order_provider.dart';
import 'package:relooka/services/auth_service.dart';
import 'package:relooka/widgets/custom_button.dart';
import 'package:relooka/widgets/page_shell.dart';
import 'package:relooka/widgets/payment_sheet.dart';

/// Profile: ReLooka ID, order history, payment methods and wardrobe overview.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.user;

    if (user == null) {
      return PageShell(
        route: null,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(children: [
                const Text('Log in to see your profile.'),
                const SizedBox(height: 16),
                CustomButton(
                  label: 'Log in',
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed(AppRoutes.login),
                ),
              ]),
            ),
          ),
        ],
      );
    }

    final orders = context.watch<OrderProvider>();
    final listings = context.watch<ListingProvider>();
    final wide = MediaQuery.of(context).size.width >= 900;

    final orderSection = _orders(context, orders.orders);

    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _payments(context, orders),
        const SizedBox(height: 28),
        _wardrobe(context, listings.listings),
      ],
    );

    return PageShell(
      route: null,
      children: [
        _header(context, user),
        const SizedBox(height: 32),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: orderSection),
              const SizedBox(width: 32),
              Expanded(flex: 5, child: side),
            ],
          )
        else ...[
          orderSection,
          const SizedBox(height: 28),
          side,
        ],
        const SizedBox(height: 32),
        CustomButton(
          label: 'Log out',
          leadingIcon: Icons.logout,
          style: CustomButtonStyle.outline,
          onPressed: () {
            final nav = Navigator.of(context);
            context.read<AuthService>().logout();
            context.read<OrderProvider>().clear();
            context.read<ListingProvider>().clear();
            context.read<CartProvider>().clear();
            nav.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
          },
        ),
      ],
    );
  }

  // ---- Profile header -----------------------------------------------------

  Widget _header(BuildContext context, AppUser u) {
    Widget info(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(right: 20, top: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(text,
                style: const TextStyle(color: AppColors.textSecondary)),
          ]),
        );

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.dark,
            child: Text(
              u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
              style: AppTheme.heading(size: 28, color: Colors.white),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(u.name, style: AppTheme.heading(size: 28)),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: u.reLookaId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ReLooka ID copied')),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.chip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('ReLooka ID  ',
                        style: TextStyle(fontSize: 12)),
                    Text(u.reLookaId,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, letterSpacing: 1)),
                    const SizedBox(width: 8),
                    const Icon(Icons.copy, size: 14),
                  ]),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(children: [
                info(Icons.phone_outlined, '+91 ${u.mobile}'),
                info(Icons.mail_outline, u.email),
                info(Icons.location_on_outlined, u.pincode),
                info(Icons.person_outline, u.gender),
                info(Icons.badge_outlined, 'ID ${u.maskedGovId}'),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  // ---- Order history ------------------------------------------------------

  Widget _orders(BuildContext context, List<Order> orders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Order History'),
        if (orders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(children: [
              const Text('No rentals yet.',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 14),
              CustomButton(
                label: 'Browse Rentals',
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed(AppRoutes.rent),
              ),
            ]),
          )
        else
          for (final o in orders) _orderCard(context, o),
      ],
    );
  }

  Widget _orderCard(BuildContext context, Order o) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(o.id,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(o.status,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success)),
              ),
            ]),
            const SizedBox(height: 2),
            Text(o.dateLabel,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
            const Divider(height: 22),
            for (final l in o.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          Text(l.detail,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Text(rupees(l.price)),
                  ],
                ),
              ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text('Paid via ${o.paymentLabel}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ),
                Text('Total ${rupees(o.total)}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            Text('Includes ${rupees(o.deposits)} refundable deposit',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),

            // Track Order button
            const SizedBox(height: 14),
            CustomButton(
              label: 'Track Order',
              leadingIcon: Icons.location_on_outlined,
              expanded: true,
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.orderTracking,
                  arguments: o,
                );
              },
            ),
          ],
        ),
      );

  // ---- Payment methods ----------------------------------------------------

  Widget _payments(BuildContext context, OrderProvider orders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Payment Methods'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (orders.methods.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('No UPI or card saved yet.',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              for (final m in orders.methods)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(m.type == PaymentType.upi
                      ? Icons.account_balance_wallet_outlined
                      : Icons.credit_card),
                  title: Text(m.label),
                  subtitle: Text(m.typeName),
                  trailing: IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        context.read<OrderProvider>().removePayment(m),
                  ),
                ),
              CustomButton(
                label: 'Add UPI / Card',
                leadingIcon: Icons.add,
                style: CustomButtonStyle.outline,
                onPressed: () async {
                  final provider = context.read<OrderProvider>();
                  final method = await showAddPaymentSheet(context);
                  if (method != null) provider.addPayment(method);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---- My wardrobe --------------------------------------------------------

  Widget _wardrobe(
      BuildContext context, List<OutfitListing> listings) {
    final total = listings.length;
    final underReview =
        listings.where((l) => l.status == 'Under review').length;
    final live = total - underReview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('My Wardrobe'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your clothing collection',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.checkroom_outlined,
                      color: AppColors.textSecondary, size: 25),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  _wardrobeStat(total.toString(), 'In wardrobe'),
                  const SizedBox(width: 8),
                  _wardrobeStat(live.toString(), 'Live'),
                  const SizedBox(width: 8),
                  _wardrobeStat(underReview.toString(), 'Under review'),
                ],
              ),

              const SizedBox(height: 18),

              if (listings.isEmpty)
                const Text(
                  'Your wardrobe is empty. Start adding outfits to make them available for rental.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                )
              else ...[
                const Text(
                  'Recently added',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),

                for (final listing in listings.take(2))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 48,
                            height: 56,
                            child: listing.photos.isEmpty
                                ? const ColoredBox(
                                    color: AppColors.border,
                                    child: Icon(Icons.checkroom_outlined),
                                  )
                                : Image.memory(
                                    listing.photos.first.bytes,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                listing.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${listing.category} · ${rupees(listing.rentPerDay)}/day',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.chip,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            listing.status,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],

              const SizedBox(height: 8),

              CustomButton(
                label: 'Manage Wardrobe',
                leadingIcon: Icons.checkroom_outlined,
                expanded: true,
                buttonColor: AppColors.dark,
                textColor: Colors.white,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.lender),
              ),

              const SizedBox(height: 10),

              const Text(
                'Add outfits, manage listings and check their status.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _wardrobeStat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 5,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.chip,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTheme.heading(size: 22),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
