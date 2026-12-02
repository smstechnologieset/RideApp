import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/models/pro_models.dart';
import '../core/theme/pro_colors.dart';

class ProBrandLogo extends StatelessWidget {
  const ProBrandLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * .25),
        child: Image.asset(
          'assets/branding/zemengo_logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          semanticLabel: 'ZemenGo logo',
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: ProColors.primary,
            alignment: Alignment.center,
            child: Text(
              'Z',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: size * .52,
              ),
            ),
          ),
        ),
      );
}

class ProDemoNotice extends StatelessWidget {
  const ProDemoNotice({super.key, required this.text, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: ProColors.primarySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 17,
              color: ProColors.primary,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  color: ProColors.onPrimaryFixed,
                  height: 1.4,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      );
}

class ProPhoto extends StatelessWidget {
  const ProPhoto(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.cacheWidth = 960,
  });
  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) => Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        cacheWidth: cacheWidth,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: ProColors.primarySoft,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_outlined,
            color: ProColors.primary,
          ),
        ),
      );
}

class ProLogo extends StatelessWidget {
  const ProLogo({super.key, this.height = 34, this.light = false});
  final double height;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: height,
          width: height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(height * .3),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/branding/zemengo_logo.png',
            fit: BoxFit.cover,
            semanticLabel: 'ZemenGo logo',
            errorBuilder: (_, __, ___) => Center(
              child: Text(
                'Z',
                style: TextStyle(
                  color: ProColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: height * .58,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          'Zemen',
          style: TextStyle(
            fontSize: height * .55,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
            color: light ? Colors.white : ProColors.ink,
            height: 1,
          ),
        ),
        const SizedBox(width: 5),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: height * .22,
            vertical: height * .11,
          ),
          decoration: BoxDecoration(
            color: ProColors.emerald,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'PRO',
            style: TextStyle(
              color: Colors.white,
              fontSize: height * .27,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }
}

class ProCard extends StatelessWidget {
  const ProCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.border = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final bool border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: border ? Border.all(color: const Color(0x0F000000)) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: card,
      ),
    );
  }
}

class ProSectionTitle extends StatelessWidget {
  const ProSectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: 10),
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: ProColors.ink,
                  letterSpacing: -.2,
                ),
              ),
            ),
            if (action != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: ProColors.primary,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  action!,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
      );
}

class ProPill extends StatelessWidget {
  const ProPill(
    this.label, {
    super.key,
    this.color = ProColors.primary,
    this.background,
    this.icon,
    this.dense = false,
  });

  final String label;
  final Color color;
  final Color? background;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10,
          vertical: dense ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: background ?? color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: dense ? 11 : 13, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: dense ? 10 : 11,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.1,
              ),
            ),
          ],
        ),
      );
}

Color stageColor(OrderStage stage) => switch (stage) {
      OrderStage.submitted => ProColors.amber,
      OrderStage.accepted => ProColors.primary,
      OrderStage.preparing => const Color(0xFF8A4DFF),
      OrderStage.ready => ProColors.emerald,
      OrderStage.collected => ProColors.cyan,
      OrderStage.delivered => ProColors.muted,
      OrderStage.cancelled => ProColors.danger,
    };

Color jobColor(JobStatus status) => switch (status) {
      JobStatus.offered => ProColors.amber,
      JobStatus.accepted => ProColors.primary,
      JobStatus.arrived => ProColors.cyan,
      JobStatus.inProgress => const Color(0xFF8A4DFF),
      JobStatus.completed => ProColors.emerald,
      JobStatus.cancelled => ProColors.danger,
    };

class ProStat extends StatelessWidget {
  const ProStat({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color = ProColors.ink,
    this.hint,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color color;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13, color: ProColors.muted),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ProColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -.5,
              height: 1.1,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 3),
            Text(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: ProColors.muted),
            ),
          ],
        ],
      );
}

class ProAvatar extends StatelessWidget {
  const ProAvatar(
    this.initials, {
    super.key,
    this.size = 42,
    this.color = ProColors.primary,
    this.background = ProColors.primarySoft,
  });
  final String initials;
  final double size;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          initials,
          style: TextStyle(
            fontSize: size * .36,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      );
}

class ProEmpty extends StatelessWidget {
  const ProEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                color: ProColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: ProColors.primary, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: ProColors.muted,
                height: 1.45,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(onPressed: onAction, child: Text(action!)),
            ],
          ],
        ),
      );
}

Future<T?> showProSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ProColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: ProColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.3,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

void proSnack(BuildContext context, String message, {bool error = false}) {
  proSnackWith(ScaffoldMessenger.of(context), message, error: error);
}

/// Shows a snack through a messenger captured before an `await` or a route
/// pop, so the message still appears after the originating sheet is gone.
void proSnackWith(
  ScaffoldMessengerState messenger,
  String message, {
  bool error = false,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: error ? ProColors.danger : ProColors.ink,
        content: Text(message),
      ),
    );
}

class ProVersionLabel extends StatelessWidget {
  const ProVersionLabel({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final version = snapshot.data?.version;
          return Center(
            child: Text(
              version == null
                  ? 'Zemen Pro · demo build'
                  : 'Zemen Pro $version · demo build',
              style: const TextStyle(fontSize: 10, color: ProColors.muted),
            ),
          );
        },
      );
}

class ProPageHeader extends StatelessWidget {
  const ProPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
  });
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.6,
                      color: ProColors.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: ProColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class DocumentRow extends StatelessWidget {
  const DocumentRow(this.document, {super.key, this.onTap});
  final PartnerDocument document;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (document.state) {
      DocumentState.valid => ProColors.emerald,
      DocumentState.missing => ProColors.danger,
      DocumentState.expired => ProColors.amber,
      DocumentState.review => ProColors.primary,
    };
    final icon = switch (document.state) {
      DocumentState.valid => Icons.check_circle_rounded,
      DocumentState.missing => Icons.error_rounded,
      DocumentState.expired => Icons.schedule_rounded,
      DocumentState.review => Icons.hourglass_top_rounded,
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                document.name,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            ProPill(document.state.label, color: color, dense: true),
          ],
        ),
      ),
    );
  }
}
