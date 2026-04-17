import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/home_bloc.dart';
import '../theme/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(),
      child: Scaffold(
        backgroundColor: bgPrimary,
        appBar: _buildAppBar(),
        body: const _HomeBody(),
      ),
    );
  }
 // . shared secret ICON_SEtting     APPBAR
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 48,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: accentRed,
              shape: BoxShape.circle, //red dot
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'SharedSecret',
            style: AppTypography.body(size: 16, weight: FontWeight.w600),
          ),
        ],
      ),
      actions: [ //settings icon
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: textMuted, size: 20),
          onPressed: () {},
        ),
      ],
    );
  }
} 



class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView( //provide scroll to hero card , then quick actions then grid 
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _buildHeroCard(),
          const SizedBox(height: 24),
          _buildSectionLabel('QUICK ACTIONS'),
          const SizedBox(height: 12),
          _buildQuickActionsGrid(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

 //info of the app is written on hero card 
  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgHero,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: accentRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'SECURE · PROXIMITY-ONLY',
                style: AppTypography.mono(size: 9, letterSpacing: 0.1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Your secrets,',
            style: AppTypography.display(),
          ),
          Text(
            'split in two.',
            style: AppTypography.displayItalic(),
          ),
          const SizedBox(height: 12),
          Text(
            'Files are divided into encrypted shards stored on separate devices. They can only be read when both parties meet in person.',
            style: AppTypography.body(size: 11, color: textDim),
          ),
          const SizedBox(height: 16),
          _buildShardSplitBar(),
        ],
      ),
    );
  }
 //red gry line
  Widget _buildShardSplitBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              color: accentRed,
              borderRadius: BorderRadius.horizontal(left: Radius.circular(2)),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              color: Color(0xFF2A2A2A),
              borderRadius: BorderRadius.horizontal(right: Radius.circular(2)),
            ),
          ),
        ),
      ],
    );
  }
//label ; QUICK ACTION
  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: AppTypography.label(),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.2,
      children: [
        _ActionCard(
          icon: Icons.add,
          iconColor: accentRed,
          title: 'New Secret',
          subtitle: 'Split & encrypt file',
          onTap: () => context.push('/create'),
        ),
        _ActionCard(
          icon: Icons.visibility_outlined,
          iconColor: textMuted,
          title: 'View Secret',
          subtitle: 'Requires proximity',
          onTap: () => context.push('/view'),
        ),
        _ActionCard(
          icon: Icons.folder_outlined,
          iconColor: textMuted,
          title: 'My Files',
          subtitle: 'Browse shards',
          onTap: () => context.push('/files'),
        ),
        _ActionCard(
          icon: Icons.settings_outlined,
          iconColor: textMuted,
          title: 'Settings',
          subtitle: 'Device & trust',
          onTap: () => context.push('/settings'),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgSurface2,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 12),
            Text(title, style: AppTypography.body(size: 13, weight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTypography.body(size: 11, color: textDim)),
          ],
        ),
      ),
    );
  }
}
