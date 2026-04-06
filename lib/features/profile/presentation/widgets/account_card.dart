import 'package:budgetly/core/helpers/helpers.dart';
import 'package:budgetly/features/finance/domain/account.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/theme.dart';

class AccountCard extends StatelessWidget {
  final Account account;
  final bool isEdit;
  final Function()? onEdit;
  final Function()? onDelete;

  const AccountCard({
    super.key,
    this.isEdit = false,
    required this.account,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isEdit ? 200 : 160,
      margin: EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (account.type == 'bank') ...[
                Icon(Icons.account_balance, color: Color(0xFF2D6A4F), size: 32),
              ] else if (account.type == "e-wallet") ...[
                Icon(
                  Icons.account_balance_wallet,
                  color: Color(0xFF2D6A4F),
                  size: 32,
                ),
              ] else ...[
                Icon(Icons.payments, color: Color(0xFF2D6A4F), size: 32),
              ],
              if (isEdit) ...[
                Row(
                  children: [
                    InkWell(
                      onTap: () => onEdit?.call(),
                      child: Icon(
                        Icons.edit,
                        color: AppTheme.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 15),
                    InkWell(
                      onTap: () => onDelete?.call(),
                      child: Icon(
                        Icons.delete,
                        color: AppTheme.error,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: const Color(0xFF596060),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                account.balance.toCurrency(),
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3433),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
