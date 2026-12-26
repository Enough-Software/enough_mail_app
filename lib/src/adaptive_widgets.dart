/// App-level adaptive widget helpers built on `package:adaptive_platform_ui`.
///
/// This library re-exports `adaptive_platform_ui` and adds a small set of
/// widgets for app-specific uses that the package does not provide directly
/// (decorated text fields, popup action sheets, sliver app bars, dialogs and
/// the like). The remaining widgets are the platform-native Material and
/// Cupertino widgets that `adaptive_platform_ui` itself wraps.
library;

import 'dart:ui';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

export 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

// ---------------------------------------------------------------------------
// Icons
// ---------------------------------------------------------------------------

/// Common icons for both Cupertino and Material (subset used by the app).
class AdaptiveIcons {
  AdaptiveIcons._();

  static bool get _isCupertino => PlatformInfo.isIOS;

  static IconData get ok =>
      _isCupertino ? CupertinoIcons.check_mark : Icons.done;

  static IconData get cancel =>
      _isCupertino ? CupertinoIcons.clear : Icons.cancel;

  static IconData get clear =>
      _isCupertino ? CupertinoIcons.xmark_circle_fill : Icons.clear;

  static IconData get bold =>
      _isCupertino ? CupertinoIcons.bold : Icons.format_bold;

  static IconData get italic =>
      _isCupertino ? CupertinoIcons.italic : Icons.format_italic;

  static IconData get underlined =>
      _isCupertino ? CupertinoIcons.underline : Icons.format_underline;

  static IconData get strikethrough =>
      _isCupertino ? CupertinoIcons.strikethrough : Icons.format_strikethrough;

  static IconData get info => _isCupertino ? CupertinoIcons.info : Icons.info;

  static IconData get add => _isCupertino ? CupertinoIcons.add : Icons.add;

  static IconData get copy =>
      _isCupertino ? CupertinoIcons.rectangle_on_rectangle : Icons.copy;

  static IconData get delete =>
      _isCupertino ? CupertinoIcons.delete : Icons.delete;

  static IconData get edit => _isCupertino ? CupertinoIcons.pencil : Icons.edit;

  static IconData get send =>
      _isCupertino ? CupertinoIcons.paperplane : Icons.send;

  static IconData get settings =>
      _isCupertino ? CupertinoIcons.settings : Icons.settings;

  static IconData get refresh =>
      _isCupertino ? CupertinoIcons.refresh : Icons.refresh;

  static IconData get person =>
      _isCupertino ? CupertinoIcons.person : Icons.person;

  static IconData get group =>
      _isCupertino ? CupertinoIcons.group : Icons.group;

  static IconData get account =>
      _isCupertino ? CupertinoIcons.person_circle : Icons.account_circle;

  static IconData get mailUnread =>
      _isCupertino ? CupertinoIcons.envelope_badge : Icons.mark_email_unread;

  static IconData get mailRead => _isCupertino
      ? CupertinoIcons.envelope_open
      : Icons.mark_email_read_outlined;
}

// ---------------------------------------------------------------------------
// Small helper
// ---------------------------------------------------------------------------

Widget _cupertinoOrMaterial(
  Widget Function() cupertino,
  Widget Function() material,
) => PlatformInfo.isIOS ? cupertino() : material();

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

/// Platform aware `TextButton` replacement.
class AdaptiveTextButton extends StatelessWidget {
  const AdaptiveTextButton({
    super.key,
    this.onPressed,
    this.child,
    this.color,
    this.padding,
  });

  final VoidCallback? onPressed;
  final Widget? child;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => AdaptiveButton.child(
    onPressed: onPressed,
    style: AdaptiveButtonStyle.plain,
    color: color,
    padding: padding,
    child: child ?? const SizedBox.shrink(),
  );
}

/// Platform aware `ElevatedButton` replacement.
class AdaptiveFilledButton extends StatelessWidget {
  const AdaptiveFilledButton({
    super.key,
    this.onPressed,
    this.child,
    this.color,
    this.padding,
  });

  final VoidCallback? onPressed;
  final Widget? child;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => AdaptiveButton.child(
    onPressed: onPressed,
    color: color,
    padding: padding,
    child: child ?? const SizedBox.shrink(),
  );
}

/// Cupertino-specific data for [AdaptiveIconButton].
class AdaptiveCupertinoIconButtonData {
  const AdaptiveCupertinoIconButtonData({this.icon, this.padding, this.color});

  final Widget? icon;
  final EdgeInsetsGeometry? padding;
  final Color? color;
}

/// Platform aware `IconButton` replacement.
class AdaptiveIconButton extends StatelessWidget {
  const AdaptiveIconButton({
    super.key,
    this.icon,
    this.onPressed,
    this.color,
    this.padding,
    this.cupertino,
  });

  final Widget? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final AdaptiveCupertinoIconButtonData Function(
    BuildContext,
    dynamic platform,
  )?
  cupertino;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final data = cupertino?.call(context, null);
      return CupertinoButton(
        onPressed: onPressed,
        padding: data?.padding ?? padding ?? const EdgeInsets.all(8),
        color: data?.color ?? color,
        child: data?.icon ?? icon ?? const SizedBox.shrink(),
      );
    }
    return IconButton(
      onPressed: onPressed,
      icon: icon ?? const SizedBox.shrink(),
      color: color,
      padding: padding ?? const EdgeInsets.all(8),
    );
  }
}

/// Dense icon button used for compact toolbar actions.
class AdaptiveDenseIconButton extends StatelessWidget {
  const AdaptiveDenseIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.color,
    this.padding = const EdgeInsets.all(8),
    this.tooltip,
  });

  final VoidCallback onPressed;
  final Widget icon;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoButton(
        onPressed: onPressed,
        padding: padding,
        child: IconTheme.merge(
          data: IconThemeData(
            size: 20,
            color: color ?? CupertinoColors.secondaryLabel,
          ),
          child: icon,
        ),
      );
    }
    return IconButton(
      onPressed: onPressed,
      icon: icon,
      color: color,
      padding: padding,
      tooltip: tooltip,
    );
  }
}

/// Simple replacement for `TextButton.icon`.
class AdaptiveTextButtonIcon extends StatelessWidget {
  const AdaptiveTextButtonIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.onLongPress,
    this.style,
    this.backgroundColor,
  });

  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final Widget icon;
  final Widget label;
  final ButtonStyle? style;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoButton(
        onPressed: onPressed,
        padding: const EdgeInsets.all(8),
        color: backgroundColor,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),
            Flexible(child: label),
          ],
        ),
      );
    }
    return TextButton.icon(
      onPressed: onPressed,
      onLongPress: onLongPress,
      icon: icon,
      label: label,
      style:
          style ??
          (backgroundColor != null
              ? TextButton.styleFrom(backgroundColor: backgroundColor)
              : null),
    );
  }
}

/// Simple replacement for `ElevatedButton.icon`.
class AdaptiveFilledButtonIcon extends StatelessWidget {
  const AdaptiveFilledButtonIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.onLongPress,
    this.style,
    this.backgroundColor,
  });

  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final Widget icon;
  final Widget label;
  final ButtonStyle? style;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoButton.filled(
        onPressed: onPressed,
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),
            Flexible(child: label),
          ],
        ),
      );
    }
    return ElevatedButton.icon(
      onPressed: onPressed,
      onLongPress: onLongPress,
      icon: icon,
      label: label,
      style:
          style ??
          (backgroundColor != null
              ? ElevatedButton.styleFrom(backgroundColor: backgroundColor)
              : null),
    );
  }
}

// ---------------------------------------------------------------------------
// List tiles
// ---------------------------------------------------------------------------

/// Selectable platform list tile.
class AdaptiveSelectableListTile extends StatelessWidget {
  const AdaptiveSelectableListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.enabled = true,
    this.contentPadding,
    this.tileColor,
    this.visualDensity,
    this.dense,
    this.isThreeLine = false,
  });

  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool enabled;
  final EdgeInsetsGeometry? contentPadding;
  final Color? tileColor;
  final VisualDensity? visualDensity;
  final bool? dense;
  final bool isThreeLine;

  @override
  Widget build(BuildContext context) => AdaptiveListTile(
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: trailing,
    onTap: onTap,
    onLongPress: onLongPress,
    selected: selected,
    enabled: enabled,
    backgroundColor: tileColor,
    padding: contentPadding,
  );
}

// ---------------------------------------------------------------------------
// Checkbox / radio list tiles
// ---------------------------------------------------------------------------

/// Platform aware checkbox list tile.
class AdaptiveCheckboxListTile extends StatelessWidget {
  const AdaptiveCheckboxListTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.activeColor,
    this.selected = false,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget? title;
  final Widget? subtitle;
  final Color? activeColor;
  final bool selected;

  @override
  Widget build(BuildContext context) => AdaptiveListTile(
    selected: selected,
    title: title,
    subtitle: subtitle,
    leading: AdaptiveCheckbox(
      value: value,
      onChanged: onChanged,
      activeColor: activeColor,
    ),
    onTap: onChanged == null ? null : () => onChanged!(!(value == true)),
  );
}

/// Platform aware radio list tile.
class AdaptiveRadioListTile<T> extends StatelessWidget {
  const AdaptiveRadioListTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.activeColor,
    this.toggable = false,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget? title;
  final Widget? subtitle;
  final Color? activeColor;
  final bool toggable;

  @override
  Widget build(BuildContext context) => AdaptiveListTile(
    title: title,
    subtitle: subtitle,
    leading: AdaptiveRadio<T>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: activeColor,
      toggleable: toggable,
    ),
    onTap: onChanged == null
        ? null
        : () => onChanged!(toggable && value == groupValue ? null : value),
  );
}

// ---------------------------------------------------------------------------
// Text fields
// ---------------------------------------------------------------------------

/// Platform aware replacement for the Material `TextField`.
class AdaptiveDecoratedTextField extends StatelessWidget {
  const AdaptiveDecoratedTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.autofocus = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.autofillHints,
    this.cupertinoShowLabel = true,
    this.cupertinoAlignLabelOnTop = false,
    this.cupertinoSuffixMode = OverlayVisibilityMode.always,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool autofocus;
  final bool obscureText;
  final bool autocorrect;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;
  final bool cupertinoShowLabel;
  final bool cupertinoAlignLabelOnTop;
  final OverlayVisibilityMode cupertinoSuffixMode;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final icon = decoration.icon;
      Widget content = CupertinoTextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofocus: autofocus,
        autocorrect: autocorrect,
        obscureText: obscureText,
        onChanged: onChanged,
        placeholder: cupertinoShowLabel
            ? decoration.hintText ?? decoration.labelText
            : decoration.labelText ?? decoration.hintText,
        prefix:
            decoration.prefix ??
            decoration.prefixIcon ??
            (cupertinoShowLabel ? null : icon),
        suffix: decoration.suffix ?? decoration.suffixIcon,
        suffixMode: cupertinoSuffixMode,
        clearButtonMode: OverlayVisibilityMode.editing,
        onSubmitted: onSubmitted,
        onEditingComplete: onEditingComplete,
        inputFormatters: inputFormatters,
        textCapitalization: textCapitalization,
        style: style,
        textAlign: textAlign,
        readOnly: readOnly,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        enabled: enabled,
        onTap: onTap,
        autofillHints: autofillHints,
      );
      final labelText = decoration.labelText;
      if (cupertinoShowLabel && cupertinoAlignLabelOnTop && labelText != null) {
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 4),
              child: Text(
                labelText,
                style: TextStyle(
                  fontSize: 12,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ),
            content,
          ],
        );
      }
      return content;
    }

    return TextField(
      controller: controller,
      focusNode: focusNode,
      decoration: decoration,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      textAlign: textAlign,
      autofocus: autofocus,
      obscureText: obscureText,
      autocorrect: autocorrect,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      inputFormatters: inputFormatters,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      autofillHints: autofillHints,
    );
  }
}

// ---------------------------------------------------------------------------
// Progress indicators
// ---------------------------------------------------------------------------

/// Platform aware progress indicator.
class AdaptiveProgressIndicator extends StatelessWidget {
  const AdaptiveProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) => _cupertinoOrMaterial(
    () => const CupertinoActivityIndicator(),
    () => const CircularProgressIndicator(),
  );
}

/// Platform aware circular progress indicator.
class AdaptiveCircularProgressIndicator extends StatelessWidget {
  const AdaptiveCircularProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) => _cupertinoOrMaterial(
    () => const CupertinoActivityIndicator(),
    () => const CircularProgressIndicator(),
  );
}

// ---------------------------------------------------------------------------
// Dropdown
// ---------------------------------------------------------------------------

/// Material-specific configuration for [AdaptiveDropdownButton].
class AdaptiveMaterialDropdownButtonData<T> {
  const AdaptiveMaterialDropdownButtonData({this.isExpanded, this.isDense});

  final bool? isExpanded;
  final bool? isDense;
}

/// Cupertino-specific configuration for [AdaptiveDropdownButton].
class AdaptiveCupertinoDropdownButtonData<T> {
  const AdaptiveCupertinoDropdownButtonData({
    this.items,
    this.value,
    this.hint,
    this.onChanged,
  });

  final List<DropdownMenuItem<T>>? items;
  final T? value;
  final Widget? hint;
  final ValueChanged<T?>? onChanged;
}

/// Platform aware `DropdownButton`.
class AdaptiveDropdownButton<T> extends StatelessWidget {
  const AdaptiveDropdownButton({
    super.key,
    required this.items,
    this.value,
    this.hint,
    this.onChanged,
    this.selectedItemBuilder,
    this.material,
    this.cupertino,
  });

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final Widget? hint;
  final ValueChanged<T?>? onChanged;
  final List<Widget> Function(BuildContext context)? selectedItemBuilder;
  final AdaptiveMaterialDropdownButtonData<T> Function(
    BuildContext,
    dynamic platform,
  )?
  material;
  final AdaptiveCupertinoDropdownButtonData<T> Function(
    BuildContext,
    dynamic platform,
  )?
  cupertino;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final data = cupertino?.call(context, null);
      final effectiveItems = data?.items ?? items;
      final effectiveValue = data?.value ?? value;
      final selectedChild = _selectedChild(effectiveItems, effectiveValue);
      return CupertinoButton(
        onPressed: () => _showCupertinoPicker(
          context,
          data?.hint ?? hint,
          selectedChild,
          effectiveItems,
          data?.onChanged ?? onChanged,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: DefaultTextStyle.merge(
                child: selectedChild ?? hint ?? const Text(''),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(CupertinoIcons.chevron_down, size: 18),
          ],
        ),
      );
    }

    final data = material?.call(context, null);
    return DropdownButton<T>(
      items: items,
      value: value,
      hint: hint,
      onChanged: onChanged,
      selectedItemBuilder: selectedItemBuilder,
      isExpanded: data?.isExpanded ?? false,
      isDense: data?.isDense ?? false,
    );
  }

  Widget? _selectedChild(List<DropdownMenuItem<T>> items, T? value) {
    for (final item in items) {
      if (item.value == value) {
        return item.child;
      }
    }
    return null;
  }

  Future<void> _showCupertinoPicker(
    BuildContext context,
    Widget? hint,
    Widget? selectedChild,
    List<DropdownMenuItem<T>> items,
    ValueChanged<T?>? onChanged,
  ) async {
    final result = await showCupertinoModalPopup<T>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        actions: [
          for (final item in items)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(item.value),
              child: item.child,
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(CupertinoLocalizations.of(ctx).cancelButtonLabel),
        ),
      ),
    );
    if (result != null) {
      onChanged?.call(result);
    }
  }
}

// ---------------------------------------------------------------------------
// Stepper, chips and toggles
// ---------------------------------------------------------------------------

/// Platform aware `Stepper` replacement.
class AdaptiveStepper extends StatelessWidget {
  const AdaptiveStepper({
    super.key,
    required this.steps,
    this.currentStep = 0,
    this.onStepTapped,
    this.onStepContinue,
    this.onStepCancel,
  });

  final List<Step> steps;
  final int currentStep;
  final ValueChanged<int>? onStepTapped;
  final VoidCallback? onStepContinue;
  final VoidCallback? onStepCancel;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Stepper(
      steps: steps,
      currentStep: currentStep,
      onStepTapped: onStepTapped,
      onStepContinue: onStepContinue,
      onStepCancel: onStepCancel,
    ),
  );
}

/// Simple cross-platform `Chip` replacement.
class AdaptiveChip extends StatelessWidget {
  const AdaptiveChip({
    super.key,
    required this.label,
    this.deleteIcon,
    this.onDeleted,
  });

  final Widget label;
  final Widget? deleteIcon;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Chip(label: label, deleteIcon: deleteIcon, onDeleted: onDeleted),
  );
}

/// Simple cross-platform `ActionChip` replacement.
class AdaptiveActionChip extends StatelessWidget {
  const AdaptiveActionChip({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final Widget label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ActionChip(label: label, onPressed: onPressed),
  );
}

/// Platform aware `ToggleButtons` replacement.
class AdaptiveToggleButtons extends StatelessWidget {
  const AdaptiveToggleButtons({
    super.key,
    required this.children,
    required this.isSelected,
    this.onPressed,
  });

  final List<Widget> children;
  final List<bool> isSelected;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ToggleButtons(
      isSelected: isSelected,
      onPressed: onPressed,
      children: children,
    ),
  );
}

// ---------------------------------------------------------------------------
// Bars and app bars
// ---------------------------------------------------------------------------

/// Simple Cupertino bar that either blurs or uses a translucent background.
class CupertinoBar extends StatelessWidget {
  const CupertinoBar({
    super.key,
    required this.child,
    this.blurBackground = false,
    this.backgroundOpacity = 1.0,
  });

  final Widget child;
  final bool blurBackground;
  final double backgroundOpacity;

  @override
  Widget build(BuildContext context) {
    final color = CupertinoTheme.of(context).barBackgroundColor
        .withValues(alpha: backgroundOpacity);
    return blurBackground
        ? ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: color, child: child),
            ),
          )
        : Container(color: color, child: child);
  }
}

/// Material configuration for [AdaptiveNavigationBar].
class AdaptiveMaterialAppBarData {
  const AdaptiveMaterialAppBarData({
    this.elevation,
    this.backgroundColor,
    this.centerTitle,
  });

  final double? elevation;
  final Color? backgroundColor;
  final bool? centerTitle;
}

/// Cupertino configuration for [AdaptiveNavigationBar].
class AdaptiveCupertinoNavigationBarData {
  const AdaptiveCupertinoNavigationBarData({
    this.transitionBetweenRoutes,
    this.trailing,
  });

  final bool? transitionBetweenRoutes;
  final Widget? trailing;
}

/// Platform aware app bar.
class AdaptiveNavigationBar extends StatelessWidget {
  const AdaptiveNavigationBar({
    super.key,
    this.title,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.trailingActions = const [],
    this.bottom,
    this.material,
    this.cupertino,
  });

  final Widget? title;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final List<Widget> trailingActions;
  final PreferredSizeWidget? bottom;
  final AdaptiveMaterialAppBarData Function(BuildContext, dynamic platform)?
  material;
  final AdaptiveCupertinoNavigationBarData Function(
    BuildContext,
    dynamic platform,
  )?
  cupertino;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return _buildCupertino(context);
    }
    return _buildMaterial(context);
  }

  ObstructingPreferredSizeWidget _buildCupertino(BuildContext context) {
    final data = cupertino?.call(context, null);
    final actions = trailingActions;
    Widget? trailing = data?.trailing;
    if (trailing == null && actions.isNotEmpty) {
      trailing = actions.length == 1
          ? actions.first
          : Row(mainAxisSize: MainAxisSize.min, children: actions);
    }
    return CupertinoNavigationBar(
      middle: title,
      leading: leading,
      trailing: trailing,
      automaticallyImplyLeading: automaticallyImplyLeading,
      transitionBetweenRoutes: data?.transitionBetweenRoutes ?? true,
    );
  }

  PreferredSizeWidget _buildMaterial(BuildContext context) {
    final data = material?.call(context, null);
    return AppBar(
      title: title,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: trailingActions.isEmpty ? null : trailingActions,
      bottom: bottom,
      elevation: data?.elevation,
      backgroundColor: data?.backgroundColor,
      centerTitle: data?.centerTitle,
    );
  }
}

/// Material configuration for [AdaptiveRootScaffold].
class AdaptiveMaterialScaffoldData {
  const AdaptiveMaterialScaffoldData({
    this.body,
    this.backgroundColor,
    this.drawer,
    this.floatingActionButton,
    this.bottomNavBar,
  });

  final Widget? body;
  final Color? backgroundColor;
  final Widget? drawer;
  final Widget? floatingActionButton;
  final Widget? bottomNavBar;
}

/// Cupertino configuration for [AdaptiveRootScaffold]/[AdaptivePageScaffold].
class AdaptiveCupertinoPageScaffoldData {
  const AdaptiveCupertinoPageScaffoldData({this.body, this.backgroundColor});

  final Widget? body;
  final Color? backgroundColor;
}

/// Platform aware scaffold.
class AdaptiveRootScaffold extends StatelessWidget {
  const AdaptiveRootScaffold({
    super.key,
    this.appBar,
    this.body,
    this.backgroundColor,
    this.material,
    this.cupertino,
  });

  final AdaptiveNavigationBar? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final AdaptiveMaterialScaffoldData Function(BuildContext, dynamic platform)?
  material;
  final AdaptiveCupertinoPageScaffoldData Function(
    BuildContext,
    dynamic platform,
  )?
  cupertino;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final data = cupertino?.call(context, null);
      return CupertinoPageScaffold(
        backgroundColor: data?.backgroundColor ?? backgroundColor,
        navigationBar: appBar?._buildCupertino(context),
        child: data?.body ?? body ?? const SizedBox.shrink(),
      );
    }

    final data = material?.call(context, null);
    return Scaffold(
      backgroundColor: data?.backgroundColor ?? backgroundColor,
      appBar: appBar?._buildMaterial(context),
      body: data?.body ?? body,
      drawer: data?.drawer,
      floatingActionButton: data?.floatingActionButton,
      bottomNavigationBar: data?.bottomNavBar,
    );
  }
}

/// Platform aware page scaffold with a bottom bar.
class AdaptivePageScaffold extends StatelessWidget {
  const AdaptivePageScaffold({
    super.key,
    this.appBar,
    this.body,
    this.bottomBar,
    this.backgroundColor,
    this.material,
    this.cupertino,
  });

  final AdaptiveNavigationBar? appBar;
  final Widget? body;
  final Widget? bottomBar;
  final Color? backgroundColor;
  final AdaptiveMaterialScaffoldData Function(BuildContext, dynamic platform)?
  material;
  final AdaptiveCupertinoPageScaffoldData Function(
    BuildContext,
    dynamic platform,
  )?
  cupertino;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final data = cupertino?.call(context, null);
      final content = data?.body ?? body ?? const SizedBox.shrink();
      return CupertinoPageScaffold(
        backgroundColor: data?.backgroundColor ?? backgroundColor,
        navigationBar: appBar?._buildCupertino(context),
        child: bottomBar == null
            ? content
            : Column(
                children: [
                  Expanded(child: content),
                  bottomBar!,
                ],
              ),
      );
    }

    final data = material?.call(context, null);
    return Scaffold(
      backgroundColor: data?.backgroundColor ?? backgroundColor,
      appBar: appBar?._buildMaterial(context),
      body: data?.body ?? body,
      drawer: data?.drawer,
      floatingActionButton: data?.floatingActionButton,
      bottomNavigationBar: data?.bottomNavBar ?? bottomBar,
    );
  }
}

/// Platform aware sliver app bar.
class AdaptiveSliverAppBar extends StatelessWidget {
  const AdaptiveSliverAppBar({
    super.key,
    this.title,
    this.leading,
    this.floating = false,
    this.snap = false,
    this.pinned = false,
    this.stretch = false,
    this.actions,
    this.previousPageTitle,
    this.cupertinoTransitionBetweenRoutes = false,
  });

  final Widget? title;
  final Widget? leading;
  final bool floating;
  final bool snap;
  final bool pinned;
  final bool stretch;
  final List<Widget>? actions;
  final String? previousPageTitle;
  final bool cupertinoTransitionBetweenRoutes;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final actions = this.actions;
      final trailing = (actions == null || actions.isEmpty)
          ? null
          : (actions.length == 1)
          ? actions.first
          : Row(mainAxisSize: MainAxisSize.min, children: actions);
      return CupertinoSliverNavigationBar(
        largeTitle: title,
        leading: leading,
        previousPageTitle: previousPageTitle,
        trailing: trailing,
        stretch: stretch,
        transitionBetweenRoutes: cupertinoTransitionBetweenRoutes,
      );
    }
    return SliverAppBar(
      title: title,
      leading: leading,
      floating: floating,
      snap: snap,
      pinned: pinned,
      stretch: stretch,
      actions: actions,
    );
  }
}

/// Platform aware bottom bar.
class AdaptiveBottomBar extends StatelessWidget {
  const AdaptiveBottomBar({
    super.key,
    required this.child,
    this.materialElevation = 8.0,
    this.cupertinoBlurBackground = false,
    this.cupertinoBackgroundOpacity = 1.0,
  });

  final Widget child;
  final double materialElevation;
  final bool cupertinoBlurBackground;
  final double cupertinoBackgroundOpacity;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoBar(
        blurBackground: cupertinoBlurBackground,
        backgroundOpacity: cupertinoBackgroundOpacity,
        child: child,
      );
    }
    return BottomAppBar(elevation: materialElevation, child: child);
  }
}

/// Creates a [Drawer] on Material and a [CupertinoPageScaffold] on Cupertino.
class AdaptiveDrawer extends StatelessWidget {
  const AdaptiveDrawer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoPageScaffold(child: child);
    }
    return Drawer(child: child);
  }
}

// ---------------------------------------------------------------------------
// Search field
// ---------------------------------------------------------------------------

/// Full-screen Cupertino search flow used by this app.
class AdaptiveSearchFlowTextField extends StatefulWidget {
  const AdaptiveSearchFlowTextField({
    super.key,
    required this.onSubmitted,
    required this.cancelText,
    this.placeholder,
    this.controller,
    this.enabled = true,
    this.title,
  });

  final ValueChanged<String> onSubmitted;
  final String cancelText;
  final String? placeholder;
  final TextEditingController? controller;
  final bool enabled;
  final String? title;

  @override
  State<AdaptiveSearchFlowTextField> createState() =>
      _AdaptiveSearchFlowTextFieldState();
}

class _AdaptiveSearchFlowTextFieldState
    extends State<AdaptiveSearchFlowTextField> {
  final FocusNode _focusNode = FocusNode();
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _focusNode.unfocus();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).push(
            CupertinoPageRoute<void>(
              builder: (context) => CupertinoPageScaffold(
                navigationBar: CupertinoNavigationBar(
                  middle: Text(widget.title ?? ''),
                  trailing: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(widget.cancelText),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CupertinoSearchTextField(
                      autofocus: true,
                      controller: _controller,
                      placeholder: widget.placeholder,
                      onSubmitted: (value) {
                        Navigator.of(context).pop();
                        widget.onSubmitted(value);
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoSearchTextField(
    focusNode: _focusNode,
    controller: widget.controller,
    enabled: widget.enabled,
    onSubmitted: widget.onSubmitted,
    onChanged: widget.onSubmitted,
  );
}

// ---------------------------------------------------------------------------
// Dialogs
// ---------------------------------------------------------------------------

/// Common dialog actions.
enum AdaptiveDialogActions { ok, cancel, okAndCancel }

/// Platform aware dialog action text.
class AdaptiveDialogActionText extends StatelessWidget {
  const AdaptiveDialogActionText({
    super.key,
    required this.text,
    this.onPressed,
    this.isDestructiveAction = false,
    this.isDefaultAction = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isDestructiveAction;
  final bool isDefaultAction;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoDialogAction(
        onPressed: onPressed,
        isDestructiveAction: isDestructiveAction,
        isDefaultAction: isDefaultAction,
        child: Text(text),
      );
    }
    return TextButton(
      onPressed: onPressed,
      style: isDestructiveAction
          ? TextButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            )
          : null,
      child: Text(text),
    );
  }
}

/// Platform aware dialog action button.
class AdaptiveDialogActionButton extends StatelessWidget {
  const AdaptiveDialogActionButton({
    super.key,
    required this.child,
    this.onPressed,
    this.isDestructiveAction = false,
    this.isDefaultAction = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool isDestructiveAction;
  final bool isDefaultAction;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoDialogAction(
        onPressed: onPressed,
        isDestructiveAction: isDestructiveAction,
        isDefaultAction: isDefaultAction,
        child: child,
      );
    }
    return TextButton(
      onPressed: onPressed,
      style: isDestructiveAction
          ? TextButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            )
          : null,
      child: child,
    );
  }
}

/// Platform aware alert dialog.
class AdaptiveAlertDialogBuilder extends StatelessWidget {
  const AdaptiveAlertDialogBuilder({
    super.key,
    this.title,
    this.content,
    this.actions,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoAlertDialog(
        title: title,
        content: content,
        actions: actions ?? const [],
      );
    }
    return AlertDialog(title: title, content: content, actions: actions);
  }
}

/// Helps to display platform dialogs.
class AdaptiveDialogHelper {
  AdaptiveDialogHelper._();

  static Future<bool?> askForConfirmation(
    BuildContext context, {
    required String title,
    required String query,
    String? action,
    bool isDangerousAction = false,
    String? cancelActionText,
  }) {
    if (PlatformInfo.isIOS) {
      return showCupertinoDialog<bool>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: Text(title),
          content: Text(query),
          actions: [
            CupertinoDialogAction(
              child: cancelActionText != null
                  ? Text(cancelActionText)
                  : const Icon(CupertinoIcons.clear),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: isDangerousAction,
              child: Text(action ?? title),
            ),
          ],
        ),
      );
    }

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(query),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: cancelActionText != null
                ? Text(cancelActionText)
                : const Icon(Icons.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDangerousAction
                ? TextButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  )
                : null,
            child: Text(action ?? title),
          ),
        ],
      ),
    );
  }

  static Future<T?> showTextDialog<T>(
    BuildContext context,
    String title,
    String text, {
    List<Widget>? actions,
    String? okActionText,
    String? cancelActionText,
  }) => showWidgetDialog<T>(
    context,
    Text(text),
    title: title,
    actions: actions,
    okActionText: okActionText,
    cancelActionText: cancelActionText,
  );

  static Future<T?> showWidgetDialog<T>(
    BuildContext context,
    Widget content, {
    String? title,
    List<Widget>? actions,
    AdaptiveDialogActions defaultActions = AdaptiveDialogActions.ok,
    String? okActionText,
    String? cancelActionText,
  }) {
    if (PlatformInfo.isIOS) {
      final cupertinoActions =
          actions ??
          <Widget>[
            if (defaultActions == AdaptiveDialogActions.cancel ||
                defaultActions == AdaptiveDialogActions.okAndCancel)
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(false),
                child: cancelActionText != null
                    ? Text(cancelActionText)
                    : Icon(AdaptiveIcons.cancel),
              ),
            if (defaultActions == AdaptiveDialogActions.ok ||
                defaultActions == AdaptiveDialogActions.okAndCancel)
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(true),
                child: okActionText != null
                    ? Text(okActionText)
                    : Icon(AdaptiveIcons.ok),
              ),
          ];
      return showCupertinoDialog<T>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: title == null ? null : Text(title),
          content: content,
          actions: cupertinoActions,
        ),
      );
    }

    final materialActions =
        actions ??
        <Widget>[
          if (defaultActions == AdaptiveDialogActions.cancel ||
              defaultActions == AdaptiveDialogActions.okAndCancel)
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: cancelActionText != null
                  ? Text(cancelActionText)
                  : Icon(AdaptiveIcons.cancel),
            ),
          if (defaultActions == AdaptiveDialogActions.ok ||
              defaultActions == AdaptiveDialogActions.okAndCancel)
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: okActionText != null
                  ? Text(okActionText)
                  : Icon(AdaptiveIcons.ok),
            ),
        ];
    return showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: title == null ? null : Text(title),
        content: content,
        actions: materialActions,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Popup menu
// ---------------------------------------------------------------------------

/// Platform aware popup menu entry.
class AdaptivePopupEntry<T> {
  const AdaptivePopupEntry();
}

/// Platform aware popup menu item.
class AdaptivePopupItem<T> extends AdaptivePopupEntry<T> {
  const AdaptivePopupItem({required this.value, required this.child});

  final T value;
  final Widget child;
}

/// Platform aware popup menu divider.
class AdaptivePopupDivider<T> extends AdaptivePopupEntry<T> {
  const AdaptivePopupDivider();
}

/// Platform aware popup menu button.
class AdaptivePopupButton<T> extends StatelessWidget {
  const AdaptivePopupButton({
    super.key,
    required this.itemBuilder,
    this.onSelected,
    this.child,
    this.icon,
    this.title,
    this.message,
    this.cupertinoButtonPadding,
  });

  final List<AdaptivePopupEntry<T>> Function(BuildContext context) itemBuilder;
  final ValueChanged<T>? onSelected;
  final Widget? child;
  final Widget? icon;
  final Widget? title;
  final Widget? message;
  final EdgeInsets? cupertinoButtonPadding;

  @override
  Widget build(BuildContext context) {
    if (PlatformInfo.isIOS) {
      return CupertinoButton(
        onPressed: () => _showActionSheet(context),
        padding: cupertinoButtonPadding ?? const EdgeInsets.all(8),
        child: icon ?? child ?? const Icon(CupertinoIcons.ellipsis_circle),
      );
    }

    return PopupMenuButton<T>(
      itemBuilder: (context) {
        final entries = itemBuilder(context);
        final theme = Theme.of(context);
        return [
          if (title != null || message != null)
            PopupMenuItem<T>(
              enabled: false,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    DefaultTextStyle(
                      style:
                          theme.textTheme.titleMedium ??
                          const TextStyle(fontWeight: FontWeight.w600),
                      child: title!,
                    ),
                  if (message != null) ...[
                    if (title != null) const SizedBox(height: 2),
                    DefaultTextStyle(
                      style:
                          theme.textTheme.bodySmall ??
                          const TextStyle(fontSize: 12),
                      child: message!,
                    ),
                  ],
                ],
              ),
            ),
          for (final entry in entries)
            if (entry is AdaptivePopupItem<T>)
              PopupMenuItem<T>(value: entry.value, child: entry.child)
            else
              const PopupMenuDivider(),
        ];
      },
      onSelected: onSelected,
      icon: icon,
      child: child,
    );
  }

  Future<void> _showActionSheet(BuildContext context) async {
    final entries = itemBuilder(context);
    final value = await showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: title,
        message: message,
        actions: [
          for (final entry in entries)
            if (entry is AdaptivePopupItem<T>)
              CupertinoActionSheetAction(
                child: entry.child,
                onPressed: () => Navigator.of(context).pop(entry.value),
              )
            else
              const Divider(),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(CupertinoLocalizations.of(context).cancelButtonLabel),
        ),
      ),
    );
    if (value != null && onSelected != null) {
      onSelected!(value);
    }
  }
}

// ---------------------------------------------------------------------------
// Pickers and dialogs
// ---------------------------------------------------------------------------

/// Shows a platform aware dialog.
Future<T?> showAdaptivePlatformDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  if (PlatformInfo.isIOS) {
    return showCupertinoDialog<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
    );
  }
  return showDialog<T>(
    context: context,
    builder: builder,
    barrierDismissible: barrierDismissible,
  );
}
