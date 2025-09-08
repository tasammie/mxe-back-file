import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mxe_mobile/base.ui.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/core/styles/textstyles.dart';
import 'package:mxe_mobile/ui/crypto/Transactions/transaction_view_model.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/header-widget.dart';

class SwapTransactionPage extends StatefulWidget {
  const SwapTransactionPage({super.key});

  @override
  State<SwapTransactionPage> createState() => _SwapTransactionPageState();
}

class _SwapTransactionPageState extends State<SwapTransactionPage> {
  ValueNotifier<CryptoTabsSwapEnum> selectedTab =
      ValueNotifier(CryptoTabsSwapEnum.all);

  @override
  Widget build(BuildContext context) {
    return BaseView<TransactionViewModel>(
      onModelReady: (model) {
        model.init();
      },
      builder: (context, model, child) => SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(color: AppColors.bgColor),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: ValueListenableBuilder(
            valueListenable: selectedTab,
            builder: (context, tab, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header("Transactions", usePadding: false),
                12.sbH,
                Row(
                  children: CryptoTabsSwapEnum.values.map((e) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 10),
                        child: GestureDetector(
                          onTap: () {
                            selectedTab.value = e;
                            model.onTabSelected(e.code?.toInt() ?? 0);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: tab == e
                                  ? AppColors.moderateBlue
                                  : Colors.transparent,
                              border: Border.all(
                                color: tab == e
                                    ? Colors.transparent
                                    : AppColors.accentColor,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              e.title!,
                              style: AppTextStyle.labelMdBold.copyWith(
                                color: tab == e
                                    ? AppColors.white
                                    : AppColors.moderateBlue,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                12.sbH,
                // Show error state or content
                if (model.errorMessage.isNotEmpty)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.1),
                        SvgPicture.asset('empty-icon'.svg),
                        16.sbH,
                        Text("It's empty here.",
                            textAlign: TextAlign.center,
                            style: AppTextStyle.labelMdRegular.copyWith(
                              color: AppColors.bgContrast,
                              fontWeight: FontWeight.w600,
                            )),
                        16.sbH,
                      ],
                    ),
                  )
                else
                  body(tab, model),
                50.sbH,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget body(CryptoTabsSwapEnum e, TransactionViewModel model) {
    switch (e) {
      case CryptoTabsSwapEnum.all:
        return AllTrade(list: model.allTransactions, index: 0, model: model);
      case CryptoTabsSwapEnum.pending:
        return AllTrade(
            list: model.pendingTransactions, index: 1, model: model);
      case CryptoTabsSwapEnum.completed:
        return AllTrade(
            list: model.completedTransactions, index: 2, model: model);
      default:
        return AllTrade(list: [], index: 0, model: model);
    }
  }
}

class AllTrade extends StatelessWidget {
  final int index;
  final List<Map<String, dynamic>> list;
  final TransactionViewModel model;

  const AllTrade(
      {super.key, required this.list, this.index = 0, required this.model});

  @override
  Widget build(BuildContext context) {
    return (list.isNotEmpty)
        ? Column(
            children: list
                .map((e) => GestureDetector(
                      onTap: () {},
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      model.formatTransaction(e)['asset']!,
                                      style: AppTextStyle.labelMdRegular
                                          .copyWith(
                                              color: AppColors.bgContrast),
                                    ),
                                    10.sbH,
                                    Text(
                                      "Amount: ${model.formatTransaction(e)['amount']!}",
                                      style: AppTextStyle.labelXsRegular
                                          .copyWith(color: AppColors.textLight),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "Rate: ${e["rate"] ?? "N/A"}",
                                      style: AppTextStyle.paragraphMd.copyWith(
                                          color: AppColors.bgContrast),
                                    ),
                                    10.sbH,
                                    Text(
                                      "Date: ${model.formatTransaction(e)['date']!}",
                                      style: AppTextStyle.labelXsRegular
                                          .copyWith(color: AppColors.textLight),
                                    ),
                                  ],
                                )
                              ],
                            ),
                            4.sbH,
                            const Divider(),
                          ],
                        ),
                      ),
                    ))
                .toList())
        : emptyState(index);
  }

  Widget emptyState(int index) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SvgPicture.asset('empty-icon'.svg, height: 150),
          16.sbH,
          Text(
            model.getEmptyMessage(),
            textAlign: TextAlign.center,
            style: AppTextStyle.labelMdRegular.copyWith(
              color: AppColors.bgContrast,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

enum CryptoTabsSwapEnum {
  all(code: 0, title: "All"),
  pending(code: 1, title: "Pending"),
  completed(code: 2, title: "Completed");

  final String? title;
  final num? code;

  const CryptoTabsSwapEnum({this.title, this.code});
}
