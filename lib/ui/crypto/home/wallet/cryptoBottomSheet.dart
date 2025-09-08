import 'package:flutter/material.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';



class SelectCryptoCurrencyBottomSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSelect;
  final Map<String, dynamic> selectedCurrency;
  final List<Map<String, dynamic>> availableCurrencies;

  const SelectCryptoCurrencyBottomSheet({
    Key? key,
    required this.onSelect,
    required this.selectedCurrency,
    required this.availableCurrencies,
  }) : super(key: key);

  @override
  State<SelectCryptoCurrencyBottomSheet> createState() =>
      _SelectCryptoCurrencyBottomSheetState();
}

class _SelectCryptoCurrencyBottomSheetState
    extends State<SelectCryptoCurrencyBottomSheet> {
  late List<Map<String, dynamic>> filteredCurrencies;
  String searchText = "";

  @override
  void initState() {
    super.initState();
    filteredCurrencies = widget.availableCurrencies;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, top: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Search Field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search currency...",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (text) {
                  setState(() {
                    searchText = text.toLowerCase();
                    filteredCurrencies = widget.availableCurrencies
                        .where((crypto) =>
                            crypto["name"].toLowerCase().contains(searchText) ||
                            crypto["symbol"]
                                .toLowerCase()
                                .contains(searchText))
                        .toList();
                  });
                },
              ),
            ),
            SizedBox(height: 16),

            // Currency List
            Expanded(
              child: ListView.builder(
                itemCount: filteredCurrencies.length,
                itemBuilder: (context, index) {
                  final crypto = filteredCurrencies[index];
                  bool isSelected =
                      crypto["symbol"] == widget.selectedCurrency["symbol"];

                  return ListTile(
                    leading: Image.network(
                      crypto["image"] ?? "",
                      width: 30,
                      height: 30,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.image_not_supported, size: 30);
                      },
                    ),
                    title: Text(crypto["name"]),
                    subtitle: Text(crypto["symbol"].toUpperCase()),
                    trailing: isSelected
                        ? Icon(Icons.check_circle,
                            color: AppColors.moderateBlue)
                        : null,
                    onTap: () {
                      widget.onSelect(crypto); 
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
