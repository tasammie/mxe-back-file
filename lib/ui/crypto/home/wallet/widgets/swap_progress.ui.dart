

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/choose_asset_screen.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/withdraw_asset.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/complete_screen.dart';
import 'package:mxe_mobile/ui/crypto/home/wallet/widgets/swap_flow_vm.dart';


class SwapProgressScreen extends StatefulWidget {
  final SwapViewModel viewModel;

  const SwapProgressScreen({Key? key, required this.viewModel})
      : super(key: key);

  @override
  State<SwapProgressScreen> createState() => _SwapProgressScreenState();
}

class _SwapProgressScreenState extends State<SwapProgressScreen> {
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    // If you're at confirmation step on open, start polling
    if (widget.viewModel.currentStep == 2) {
      // _startStatusPolling();
    }
    // Listen to step changes and start/stop polling as needed
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    widget.viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  void _onViewModelChanged() {
    // If just moved to Confirmation step, start polling
    if (widget.viewModel.currentStep == 2 &&
        (_pollingTimer == null || !_pollingTimer!.isActive)) {
      // _startStatusPolling();
    }
    // If moved past confirmation (completed), stop polling
    if (widget.viewModel.currentStep != 2 && _pollingTimer != null) {
      _pollingTimer!.cancel();
      _pollingTimer = null;
    }
  }

 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.viewModel,
          builder: (context, _) {
            print(
                "🔢 Current step: ${widget.viewModel.currentStep}"); // ✅ Add this line
            return _buildStepContent(widget.viewModel.currentStep);
          },
        ),
      ),
    );
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0:
        return ChooseAssetScreen(viewModel: widget.viewModel);
      case 1:
        return WithdrawalScreen(viewModel: widget.viewModel);
      case 2:
        // return ConfirmationScreen(
        //   viewModel: widget.viewModel,
        //   onStatusCheckStart: _startStatusPolling,
        // );
      case 3:
        return CompletionScreen(viewModel: widget.viewModel);
      default:
        return const Center(
            child: Text("Unknown step. Please restart the process."));
    }
  }
}
