import 'package:flutter/material.dart';

class CustomHeader extends StatelessWidget {
  final String name;
  final String? subtitle;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onMenuTap;

  const CustomHeader({
    super.key,
    required this.name,
    this.subtitle,
    this.onLogoutTap,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final width = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: width > 600 ? 24 : 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: menu + greeting
          Expanded(
            child: Row(
              children: [
                // Menu button
                _buildMenuButton(context),
                const SizedBox(width: 12),

                // Greeting and name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Hi ',
                            style: textTheme.displayMedium?.copyWith(
                              color: theme.colorScheme.primary.withOpacity(
                                0.85,
                              ),
                              fontSize: width > 600 ? 24 : 20,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              name,
                              style: textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                                fontSize: width > 600 ? 24 : 20,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary.withOpacity(0.7),
                            fontSize: width > 600 ? 14 : 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Right: logout button
          if (onLogoutTap != null) _buildLogoutButton(context),
        ],
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onMenuTap, // <-- use the injected callback
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.light
                ? Colors.white
                : theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              if (theme.brightness == Brightness.light)
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Icon(
            Icons.menu_rounded,
            color: theme.colorScheme.primary,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onLogoutTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.light
                ? Colors.white
                : theme.colorScheme.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              if (theme.brightness == Brightness.light)
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Icon(
            Icons.logout_rounded,
            color: theme.colorScheme.error,
            size: 22,
          ),
        ),
      ),
    );
  }
}
