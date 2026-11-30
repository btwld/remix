part of 'bottom_sheet.dart';

extension RemixBottomSheetStylerRemixHelpers on BottomSheetStyler {
  /// Applies [value] while the sheet's body is scrolled away from the top.
  BottomSheetStyler onScrolledUnder(BottomSheetStyler value) {
    return variant(ContextVariant.widgetState(.scrolledUnder), value);
  }
}
