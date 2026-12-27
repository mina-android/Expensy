// lib/widgets/fintech_components.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

/// Modern edge-to-edge transparent top header that respects system status bar padding.
/// Matches the styling of the redesigned Home screen header.
class FintechHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final EdgeInsetsGeometry? padding;

  const FintechHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.titleWidget,
    this.actions,
    this.leading,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final topPadding = MediaQuery.of(context).padding.top;

    return Padding(
      padding: padding ??
          EdgeInsetsDirectional.only(
            top: topPadding + 14,
            start: 20,
            end: 16,
            bottom: 10,
          ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                titleWidget ??
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                    ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

/// Circular frosted tactile button used in Fintech headers for actions.
class FintechCircleButton extends StatelessWidget {
  final IconData? icon;
  final Widget? child;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? color;
  final Color? iconColor;
  final double size;

  const FintechCircleButton({
    super.key,
    this.icon,
    this.child,
    this.onPressed,
    this.onTap,
    this.tooltip,
    this.color,
    this.iconColor,
    this.size = 40,
  }) : assert(icon != null || child != null);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final action = onPressed ?? onTap;

    final defaultBg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);

    Widget btn = Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action == null
            ? null
            : () {
                AppHaptics.tap(context, HapticStrength.light);
                action();
              },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color ?? defaultBg,
            border: Border.all(
              color: hairlineBorderColor(cs),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: child ??
              Icon(
                icon,
                size: size * 0.5,
                color: iconColor ?? cs.onSurface.withValues(alpha: 0.85),
              ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

/// Modern pill-shaped segmented control replacing old underlined TabBars.
class FintechSegmentedControl<T> extends StatelessWidget {
  final List<FintechSegmentItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onValueChanged;
  final Color? activeColor;
  final Color? activeTextColor;

  const FintechSegmentedControl({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onValueChanged,
    this.activeColor,
    this.activeTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? cs.surfaceContainerHighest.withValues(alpha: 0.35)
            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hairlineBorderColor(cs),
        ),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.value == selectedValue;
          final itemColor = activeColor ?? cs.primary;
          final lightSelectedFg = activeTextColor ?? onColorFor(itemColor);

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!isSelected) {
                  AppHaptics.tap(context, HapticStrength.selection);
                  onValueChanged(item.value);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? itemColor.withValues(alpha: 0.25) : itemColor)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? Border.all(
                          color: isDark
                              ? itemColor.withValues(alpha: 0.4)
                              : Colors.transparent,
                        )
                      : null,
                  boxShadow: isSelected && !isDark
                      ? [
                          BoxShadow(
                            color: itemColor.withValues(alpha: 0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (item.icon != null) ...[
                      Icon(
                        item.icon,
                        size: 16,
                        color: isSelected
                            ? (isDark ? itemColor : lightSelectedFg)
                            : cs.onSurface.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? (isDark ? itemColor : lightSelectedFg)
                              : cs.onSurface.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                    if (item.badge != null && item.badge!.isNotEmpty) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark
                                  ? itemColor.withValues(alpha: 0.3)
                                  : lightSelectedFg.withValues(alpha: 0.18))
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.badge!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? (isDark ? itemColor : lightSelectedFg)
                                : cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class FintechSegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final String? badge;

  const FintechSegmentItem({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
  });
}

/// Contained grouped ledger container (matching Home recent activity ledger).
/// Encloses grouped items inside a sleek rounded card with hairline borders.
class FintechContainedLedger extends StatelessWidget {
  final Widget? header;
  final List<Widget> children;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final bool showDividers;
  final double dividerIndent;

  const FintechContainedLedger({
    super.key,
    this.header,
    required this.children,
    this.margin,
    this.padding,
    this.showDividers = true,
    this.dividerIndent = 68,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: hairlineBorderColor(cs),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) header!,
          if (children.isNotEmpty)
            Padding(
              padding: padding ??
                  const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < children.length; i++) ...[
                    children[i],
                    if (showDividers && i < children.length - 1)
                      Divider(
                        height: 1,
                        indent: dividerIndent,
                        endIndent: 16,
                        color: hairlineBorderColor(cs),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Modern elevated hero card with multi-stop gradients and glassmorphism.
class FintechHeroCard extends StatelessWidget {
  final Widget child;
  final Color? accentColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;

  const FintechHeroCard({
    super.key,
    required this.child,
    this.accentColor,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final color = accentColor ?? cs.primary;

    Widget content = child;
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ),
      );
    }

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      padding: onTap != null ? EdgeInsets.zero : (padding ?? const EdgeInsets.all(20)),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  color.withValues(alpha: 0.22),
                  cs.surfaceContainerHigh.withValues(alpha: 0.8),
                  cs.surfaceContainer.withValues(alpha: 0.6),
                ]
              : [
                  color.withValues(alpha: 0.08),
                  color.withValues(alpha: 0.03),
                  cs.surface,
                ],
        ),
        border: Border.all(
          color: isDark
              ? hairlineBorderColor(cs)
              : color.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: content,
    );
  }
}

/// Modern squircle Fintech FAB for secondary screens and sub-pages.
class FintechFab extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color? color;
  final Color? foregroundColor;
  final String? tooltip;
  final double size;

  const FintechFab({
    super.key,
    required this.onPressed,
    this.icon = Icons.add_rounded,
    this.color,
    this.foregroundColor,
    this.tooltip,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? cs.primary;
    final fg = foregroundColor ?? onColorFor(bg);

    Widget btn = Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppHaptics.tap(context, HapticStrength.light);
          onPressed();
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                bg,
                Color.lerp(bg, Colors.black, isDark ? 0.25 : 0.15)!,
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.25 : 0.4),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: bg.withValues(alpha: isDark ? 0.45 : 0.35),
                blurRadius: 18,
                spreadRadius: 0,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: fg, size: 26),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

/// Modern extended pill Fintech FAB with an icon and label.
class FintechExtendedFab extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color? color;
  final Color? foregroundColor;

  const FintechExtendedFab({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.color,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? cs.primary;
    final fg = foregroundColor ?? onColorFor(bg);

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppHaptics.tap(context, HapticStrength.light);
          onPressed();
        },
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                bg,
                Color.lerp(bg, Colors.black, isDark ? 0.25 : 0.15)!,
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.25 : 0.4),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: bg.withValues(alpha: isDark ? 0.45 : 0.35),
                blurRadius: 18,
                spreadRadius: 0,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Reusable Fintech Components (Item 4 & 8) ──────────────────────────────────

/// Standardized modern fintech reminder toggle container with leading icon,
/// title, optional subtitle, switch, and collapsible child content.
class FintechReminderToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? activeColor;
  final Widget? expandedContent;

  const FintechReminderToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.icon = Icons.notifications_active_outlined,
    this.activeColor,
    this.expandedContent,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = activeColor ?? cs.primary;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value
              ? accent.withValues(alpha: 0.35)
              : hairlineBorderColor(cs),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            secondary: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (value ? accent : cs.onSurface).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: value ? accent : cs.onSurface.withValues(alpha: 0.6),
                size: 20,
              ),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: subtitle != null
                ? Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  )
                : null,
            activeTrackColor: accent,
            value: value,
            onChanged: (v) {
              AppHaptics.tap(context, HapticStrength.light);
              onChanged(v);
            },
          ),
          if (value && expandedContent != null) ...[
            Divider(
              height: 1,
              thickness: 1,
              color: hairlineBorderColor(cs),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: expandedContent!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Standardized date field button matching AppDropdownFormField / theme InputDecoration style.
class FintechDateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final IconData prefixIcon;
  final DateFormat? formatter;
  final VoidCallback? onClear;
  final String? placeholder;
  final bool enabled;

  const FintechDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onDateSelected,
    this.firstDate,
    this.lastDate,
    this.prefixIcon = Icons.calendar_today_outlined,
    this.formatter,
    this.onClear,
    this.placeholder,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveFirst = firstDate ?? DateTime(2000);
    final rawLast = lastDate ?? DateTime(2100);
    final effectiveLast =
        rawLast.isBefore(effectiveFirst) ? effectiveFirst : rawLast;
    final initialCandidate = value ?? DateTime.now();
    final safeInitial = initialCandidate.isBefore(effectiveFirst)
        ? effectiveFirst
        : (initialCandidate.isAfter(effectiveLast)
            ? effectiveLast
            : initialCandidate);
    final displayText = value != null
        ? (formatter != null ? formatter!.format(value!) : formatAppDate(value!))
        : (placeholder ?? '');
    final hasValue = value != null;
    final showPlaceholder = !hasValue && displayText.isNotEmpty;
    final borderColor = cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45);
    final fillColor = enabled
        ? cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.45)
        : cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.18 : 0.25);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: !enabled
          ? null
          : () async {
              AppHaptics.tap(context, HapticStrength.light);
              final picked = await showDatePicker(
                context: context,
                initialDate: safeInitial,
                firstDate: effectiveFirst,
                lastDate: effectiveLast,
              );
              if (picked != null) {
                onDateSelected(picked);
              }
            },
      child: InputDecorator(
        isEmpty: !hasValue && !showPlaceholder,
        decoration: InputDecoration(
          labelText: label,
          enabled: enabled,
          filled: true,
          fillColor: fillColor,
          prefixIcon: Icon(
            prefixIcon,
            size: 20,
            color: enabled ? null : cs.onSurface.withValues(alpha: 0.38),
          ),
          suffixIcon: (onClear != null && hasValue && enabled)
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    onClear!();
                  },
                )
              : null,
          suffixIconConstraints:
              const BoxConstraints(minWidth: 36, minHeight: 36),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderColor, width: 1),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.25),
              width: 1,
            ),
          ),
        ),
        child: Text(
          displayText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: hasValue ? FontWeight.w600 : FontWeight.w500,
            color: !enabled
                ? cs.onSurface.withValues(alpha: 0.38)
                : (showPlaceholder
                    ? cs.onSurface.withValues(alpha: 0.5)
                    : null),
          ),
        ),
      ),
    );
  }
}

/// Standardized time field button matching [FintechDateField] and [AppDropdownFormField].
class FintechTimeField extends StatelessWidget {
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;
  final String? labelText;
  final String? placeholder;
  final VoidCallback? onClear;
  final bool enabled;
  final IconData icon;
  final String? formatOverride;

  const FintechTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.placeholder,
    this.onClear,
    this.enabled = true,
    this.icon = Icons.schedule_rounded,
    this.formatOverride,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValue = value != null;
    final displayText = hasValue
        ? (formatOverride ?? value!.format(context))
        : (placeholder ?? '');
    final showPlaceholder = !hasValue && displayText.isNotEmpty;
    final borderColor = cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45);
    final fillColor = enabled
        ? cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.45)
        : cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.18 : 0.25);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: !enabled
          ? null
          : () async {
              AppHaptics.tap(context, HapticStrength.light);
              final picked = await showTimePicker(
                context: context,
                initialTime: value ?? TimeOfDay.now(),
              );
              if (picked != null) {
                onChanged(picked);
              }
            },
      child: InputDecorator(
        isEmpty: !hasValue && !showPlaceholder,
        decoration: InputDecoration(
          labelText: labelText,
          enabled: enabled,
          filled: true,
          fillColor: fillColor,
          prefixIcon: Icon(
            icon,
            size: 20,
            color: enabled ? null : cs.onSurface.withValues(alpha: 0.38),
          ),
          suffixIcon: (onClear != null && hasValue && enabled)
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    onClear!();
                  },
                )
              : null,
          suffixIconConstraints:
              const BoxConstraints(minWidth: 36, minHeight: 36),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderColor, width: 1),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.25),
              width: 1,
            ),
          ),
        ),
        child: Text(
          displayText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: hasValue ? FontWeight.w600 : FontWeight.w500,
            color: !enabled
                ? cs.onSurface.withValues(alpha: 0.38)
                : (showPlaceholder
                    ? cs.onSurface.withValues(alpha: 0.5)
                    : null),
          ),
        ),
      ),
    );
  }
}

/// Metric summary chip with tinted surface container, colored border, and
/// uppercase label matching LoansScreen design.
class FintechSummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const FintechSummaryChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.15 : 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Auto-formats MM/YY expiry dates, auto-inserting the slash after 2 digits.
class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll('/', '');
    if (text.length > 4) {
      text = text.substring(0, 4);
    }

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(text[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Modern standardized Fintech confirmation or informational dialog.
class FintechDialog extends StatelessWidget {
  final Widget? icon;
  final String title;
  final String? content;
  final Widget? body;
  final List<Widget>? actions;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final bool isDestructive;
  final EdgeInsetsGeometry? contentPadding;

  const FintechDialog({
    super.key,
    this.icon,
    required this.title,
    this.content,
    this.body,
    this.actions,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.isDestructive = false,
    this.contentPadding,
  });

  static Future<bool?> show(
    BuildContext context, {
    Widget? icon,
    required String title,
    String? content,
    Widget? body,
    List<Widget>? actions,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    bool isDestructive = false,
    EdgeInsetsGeometry? contentPadding,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => FintechDialog(
        icon: icon,
        title: title,
        content: content,
        body: body,
        actions: actions,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        isDestructive: isDestructive,
        contentPadding: contentPadding,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final resolvedContent = body ??
        (content != null
            ? Text(
                content!,
                style: TextStyle(
                  color: cs.onSurface.withValues(alpha: 0.75),
                  height: 1.4,
                  fontSize: 14,
                ),
                textAlign: icon != null ? TextAlign.center : TextAlign.start,
              )
            : null);

    return AlertDialog(
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      contentPadding: contentPadding,
      icon: icon != null
          ? Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isDestructive ? cs.error : cs.primary)
                      .withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
            )
          : null,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        textAlign: icon != null ? TextAlign.center : TextAlign.start,
      ),
      content: resolvedContent,
      actionsAlignment: MainAxisAlignment.end,
      actions: actions ??
          [
            if (cancelText != null)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  cancelText!,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (confirmText != null)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: isDestructive ? cs.error : cs.primary,
                  foregroundColor: isDestructive ? cs.onError : cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, true);
                  onConfirm?.call();
                },
                child: Text(
                  confirmText!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
    );
  }
}

/// Standardized modern fintech card container with hairline border and
/// consistent 20px border radius adapting cleanly to light, dark, and AMOLED themes.
class FintechCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const FintechCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.color,
    this.borderColor,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final bg = color ?? cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(color: borderColor ?? hairlineBorderColor(cs), width: 1),
    );

    final inner = Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

    return Container(
      margin: margin,
      child: Material(
        color: bg,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: (onTap != null || onLongPress != null)
            ? InkWell(
                onTap: onTap == null
                    ? null
                    : () {
                        AppHaptics.tap(context, HapticStrength.light);
                        onTap!();
                      },
                onLongPress: onLongPress,
                child: inner,
              )
            : inner,
      ),
    );
  }
}

/// RTL-safe period (month/year/week) navigation bar with directional chevrons.
class PeriodNavigatorBar extends StatelessWidget {
  final String label;
  final String? subtitle;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onLabelTap;
  final bool previousEnabled;
  final bool nextEnabled;
  final Color? accentColor;
  final String? previousTooltip;
  final String? nextTooltip;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const PeriodNavigatorBar({
    super.key,
    required this.label,
    this.subtitle,
    this.onPrevious,
    this.onNext,
    this.onLabelTap,
    this.previousEnabled = true,
    this.nextEnabled = true,
    this.accentColor,
    this.previousTooltip,
    this.nextTooltip,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final accent = accentColor ?? cs.primary;
    final prevIcon =
        isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded;
    final nextIcon =
        isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(
            alpha: cs.brightness == Brightness.dark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: hairlineBorderColor(cs), width: 1),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: previousTooltip,
            onPressed: previousEnabled && onPrevious != null
                ? () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    onPrevious!();
                  }
                : null,
            icon: Icon(prevIcon, size: 24),
            color: accent,
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onLabelTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: nextTooltip,
            onPressed: nextEnabled && onNext != null
                ? () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    onNext!();
                  }
                : null,
            icon: Icon(nextIcon, size: 24),
            color: accent,
          ),
        ],
      ),
    );
  }
}

/// Reusable selectable filter pill with theme-adaptive contrast and optional icon/badge.
class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? color;
  final String? badge;
  final double height;

  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.color,
    this.badge,
    this.height = 36,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = color ?? cs.primary;
    final fg = selected ? onColorFor(accent) : cs.onSurface.withValues(alpha: 0.8);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          AppHaptics.tap(context, HapticStrength.selection);
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected
                ? accent
                : cs.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? accent : hairlineBorderColor(cs),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: fg,
                ),
              ),
              if (badge != null && badge!.isNotEmpty) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected
                        ? fg.withValues(alpha: 0.2)
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact pill-shaped action button with optional filled or tinted style.
class ActionPill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final IconData? trailingIcon;
  final Color? color;
  final bool filled;
  final EdgeInsetsGeometry? padding;

  const ActionPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailingIcon,
    this.color,
    this.filled = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final accent = color ?? cs.primary;
    final bg = filled ? accent : accent.withValues(alpha: isDark ? 0.16 : 0.1);
    final fg = filled ? onColorFor(accent) : accent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap == null
            ? null
            : () {
                AppHaptics.tap(context, HapticStrength.light);
                onTap!();
              },
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: padding ??
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: onTap == null ? cs.surfaceContainerHigh : bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: onTap == null
                  ? hairlineBorderColor(cs)
                  : (filled ? accent : accent.withValues(alpha: 0.28)),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: onTap == null ? cs.onSurface.withValues(alpha: 0.35) : fg,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: onTap == null ? cs.onSurface.withValues(alpha: 0.35) : fg,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 4),
                Icon(
                  trailingIcon,
                  size: 15,
                  color: onTap == null ? cs.onSurface.withValues(alpha: 0.35) : fg,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified pill-shaped search bar with centered text alignment (LTR & RTL),
/// focus border highlight, and animated clear button.
class FintechSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool autofocus;
  final EdgeInsetsGeometry? margin;
  final FocusNode? focusNode;

  const FintechSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onClear,
    this.autofocus = false,
    this.margin,
    this.focusNode,
  });

  @override
  State<FintechSearchBar> createState() => _FintechSearchBarState();
}

class _FintechSearchBarState extends State<FintechSearchBar> {
  FocusNode? _ownedFocusNode;
  bool _hasFocus = false;
  bool _hasText = false;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _ownedFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _ownedFocusNode = FocusNode();
    }
    _hasFocus = _effectiveFocusNode.hasFocus;
    _hasText = widget.controller.text.isNotEmpty;
    _effectiveFocusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(covariant FintechSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(_onFocusChange);
      if (widget.focusNode == null && _ownedFocusNode == null) {
        _ownedFocusNode = FocusNode();
      }
      _hasFocus = _effectiveFocusNode.hasFocus;
      _effectiveFocusNode.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChange);
      _hasText = widget.controller.text.isNotEmpty;
      widget.controller.addListener(_onTextChange);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    final focused = _effectiveFocusNode.hasFocus;
    if (focused != _hasFocus && mounted) {
      setState(() => _hasFocus = focused);
    }
  }

  void _onTextChange() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText && mounted) {
      setState(() => _hasText = hasText);
    }
  }

  void _handleClear() {
    AppHaptics.tap(context, HapticStrength.selection);
    widget.controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 44,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _hasFocus ? cs.primary : hairlineBorderColor(cs),
          width: _hasFocus ? 1.4 : 1,
        ),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: widget.controller,
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: 14),
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
          isDense: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsetsDirectional.only(end: 8),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: _hasFocus
                ? cs.primary
                : cs.onSurface.withValues(alpha: 0.55),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 42, maxHeight: 44),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 40, maxHeight: 44),
          suffixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(scale: anim, child: child),
            ),
            child: _hasText
                ? IconButton(
                    key: const ValueKey('clear'),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                    onPressed: _handleClear,
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ),
      ),
    );
  }
}

/// Animated collapsible wrapper around [FintechSearchBar].
class CollapsibleFintechSearchBar extends StatelessWidget {
  final bool visible;
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool autofocus;
  final EdgeInsetsGeometry? margin;
  final FocusNode? focusNode;

  const CollapsibleFintechSearchBar({
    super.key,
    required this.visible,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onClear,
    this.autofocus = true,
    this.margin,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: visible
            ? FintechSearchBar(
                controller: controller,
                hintText: hintText,
                onChanged: onChanged,
                onClear: onClear,
                autofocus: autofocus,
                margin: margin,
                focusNode: focusNode,
              )
            : const SizedBox(width: double.infinity, height: 0),
      ),
    );
  }
}


