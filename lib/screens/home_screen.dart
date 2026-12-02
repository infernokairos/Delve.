import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/vocab_providers.dart';
import '../themes/app_themes.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/delve_logo.dart';
import '../widgets/glassmorphic_nav_bar.dart';
import 'add_word_screen.dart';
import 'deck_detail_screen.dart';
import 'decks_screen.dart';
import 'hub_screen.dart';
import 'settings_screen.dart';

/// Responsive shell:
/// - Desktop/PC (>= 840px): Sidebar with Today, Decks, New Slip + Archive & Settings
/// - Mobile (< 840px): Floating bottom bar with Today, Decks, New Slip
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const double desktopBreakpoint = 840.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(currentTabProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= desktopBreakpoint;

    if (isDesktop) {
      final activeIndex = currentTab.clamp(0, 4);
      return Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(
              currentIndex: activeIndex,
              compact: width < 1080,
              onSelect: (index) =>
                  ref.read(currentTabProvider.notifier).state = index,
            ),
            Expanded(
              child: IndexedStack(
                index: activeIndex,
                children: const [
                  HubScreen(key: ValueKey('today'), isDesktopShell: true),
                  DecksScreen(key: ValueKey('decks'), isDesktopShell: true),
                  AddWordScreen(key: ValueKey('capture'), isDesktopShell: true),
                  DeckDetailScreen(
                    key: ValueKey('archive'),
                    isArchiveView: true,
                    embeddedInShell: true,
                  ),
                  SettingsScreen(
                    key: ValueKey('settings'),
                    embeddedInShell: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final mobileIndex = currentTab > 2 ? 0 : currentTab.clamp(0, 2);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          IndexedStack(
            index: mobileIndex,
            children: const [
              HubScreen(key: ValueKey('today')),
              DecksScreen(key: ValueKey('decks')),
              AddWordScreen(key: ValueKey('capture')),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassmorphicNavBar(
              currentIndex: mobileIndex,
              onTap: (index) =>
                  ref.read(currentTabProvider.notifier).state = index,
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends ConsumerWidget {
  final int currentIndex;
  final bool compact;
  final ValueChanged<int> onSelect;

  const _DesktopSidebar({
    required this.currentIndex,
    required this.compact,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final state = ref.watch(delveProvider);
    final auth = ref.watch(authProvider);
    final now = DateTime.now();

    final dueDeck = state.todayDueDeck(now);
    final dueDeckCount =
        dueDeck == null ? 0 : state.slipsInPacket(dueDeck.id).length;
    final totalDueToday = dueDeckCount + state.remainingArchiveDrawSlips.length;
    final totalDecks = state.packets
        .where((p) => p.isOpen || state.slipsInPacket(p.id).isNotEmpty)
        .length;
    final archiveCount = state.archivedSlips.length;

    return Material(
      color: colorScheme.toneSurface(0.03),
      shape: Border(
        right: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.22),
          width: 0.8,
        ),
      ),
      child: SizedBox(
        width: compact ? 80 : 236,
        child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: 26,
          ),
          child: Column(
            crossAxisAlignment:
                compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
                child: compact
                    ? const Center(child: DelveLogo(size: 34))
                    : Row(
                        children: [
                          const DelveLogo(size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: 'delve',
                                style: GoogleFonts.inter(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.1,
                                  color: colorScheme.onSurface,
                                ),
                                children: [
                                  TextSpan(
                                    text: '.',
                                    style:
                                        TextStyle(color: colorScheme.primary),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 30),

              _SidebarItem(
                icon: Icons.today_outlined,
                activeIcon: Icons.today_rounded,
                label: 'Today',
                badge: totalDueToday > 0 ? '$totalDueToday' : null,
                compact: compact,
                isActive: currentIndex == 0,
                onTap: () => onSelect(0),
              ),
              const SizedBox(height: 4),
              _SidebarItem(
                icon: Icons.layers_outlined,
                activeIcon: Icons.layers_rounded,
                label: 'Decks',
                badge: totalDecks > 0 ? '$totalDecks' : null,
                compact: compact,
                isActive: currentIndex == 1,
                onTap: () => onSelect(1),
              ),
              const SizedBox(height: 4),
              _SidebarItem(
                icon: Icons.add_circle_outline_rounded,
                activeIcon: Icons.add_circle_rounded,
                label: 'New Slip',
                compact: compact,
                isActive: currentIndex == 2,
                onTap: () => onSelect(2),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.25),
                ),
              ),

              _SidebarItem(
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2_rounded,
                label: 'Archive',
                badge: archiveCount > 0 ? '$archiveCount' : null,
                compact: compact,
                isActive: currentIndex == 3,
                onTap: () => onSelect(3),
              ),

              const Spacer(),

              _SidebarItem(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: 'Settings',
                compact: compact,
                isActive: currentIndex == 4,
                onTap: () => onSelect(4),
              ),
              const SizedBox(height: 10),

              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAuthSheet(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: compact
                        ? Icon(
                            auth.isSignedIn
                                ? Icons.cloud_done_outlined
                                : Icons.person_outline_rounded,
                            size: 20,
                            color: colorScheme.primary,
                          )
                        : Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: colorScheme.primaryContainer,
                                child: Icon(
                                  auth.isSignedIn
                                      ? Icons.person_rounded
                                      : Icons.login_rounded,
                                  size: 15,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  auth.isSignedIn
                                      ? (auth.displayName ?? 'Signed in')
                                      : 'Sign in',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String? badge;
  final bool compact;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge,
    required this.compact,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fg = widget.isActive
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;
    final bg = widget.isActive
        ? colorScheme.primaryContainer
        : _hovered
            ? colorScheme.onSurface.withValues(alpha: 0.06)
            : Colors.transparent;

    final item = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: widget.compact
              ? Icon(
                  widget.isActive ? widget.activeIcon : widget.icon,
                  size: 22,
                  color: fg,
                )
              : Row(
                  children: [
                    Icon(
                      widget.isActive ? widget.activeIcon : widget.icon,
                      size: 19,
                      color: fg,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight:
                              widget.isActive ? FontWeight.w600 : FontWeight.w500,
                          color: fg,
                        ),
                      ),
                    ),
                    if (widget.badge != null)
                      Text(
                        widget.badge!,
                        style: GoogleFonts.robotoMono(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: fg.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );

    if (widget.compact) {
      return Tooltip(message: widget.label, child: item);
    }
    return item;
  }
}
