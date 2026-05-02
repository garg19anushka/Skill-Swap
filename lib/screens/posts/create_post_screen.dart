import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/post_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/gradient_button.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});
  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey                = GlobalKey<FormState>();
  final _titleCtrl              = TextEditingController();
  final _descCtrl               = TextEditingController();
  final _skillOfferedCtrl       = TextEditingController();
  final _skillWantedCtrl        = TextEditingController();
  final _customOfferCtrl        = TextEditingController();
  String _exchangeType          = 'barter';
  bool   _isOpenRequest         = false;
  bool   _isLoading             = false;
  final  List<String> _tags     = [];

  final _availableTags = [
    'Urgent', 'Quick Help', 'Long-term',
    'Online', 'In-person', 'Flexible', 'Beginner-friendly',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose();
    _skillOfferedCtrl.dispose(); _skillWantedCtrl.dispose();
    _customOfferCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final post = await context.read<PostService>().createPost(
      title:        _titleCtrl.text.trim(),
      description:  _descCtrl.text.trim(),
      skillOffered: _skillOfferedCtrl.text.trim(),
      skillWanted:  _exchangeType == 'barter' ? _skillWantedCtrl.text.trim() : null,
      exchangeType: _exchangeType,
      customOffer:  _exchangeType == 'custom'  ? _customOfferCtrl.text.trim() : null,
      tags:         _tags,
      isOpenRequest: _isOpenRequest,
    );
    setState(() => _isLoading = false);
    if (post != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Text('Post created successfully!',
              style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w600)),
        ]),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        margin: const EdgeInsets.all(16),
      ));
      _formKey.currentState!.reset();
      for (final c in [_titleCtrl, _descCtrl, _skillOfferedCtrl, _skillWantedCtrl, _customOfferCtrl]) {
        c.clear();
      }
      setState(() { _tags.clear(); _exchangeType = 'barter'; _isOpenRequest = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground    : AppColors.background;
    final cardBg  = isDark ? AppColors.darkCardBg        : Colors.white;
    final border  = isDark ? AppColors.darkBorder        : AppColors.border;
    final textPri = isDark ? AppColors.darkTextPrimary   : AppColors.textPrimary;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final surface = isDark ? AppColors.darkSurfaceVariant: AppColors.surfaceVariant;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // ── Gradient app bar ──────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 100,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.heroGradient),
                child: Stack(children: [
                  Positioned(
                    top: -30, right: -30,
                    child: Container(
                      width: 120, height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                ]),
              ),
              title: Text('Create Post',
                  style: GoogleFonts.dmSans(
                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              centerTitle: false,
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 0, 16),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Open request toggle
                    _section(delay: 0,
                      child: _ToggleCard(
                        isDark: isDark, cardBg: cardBg, border: border,
                        textPri: textPri, textSec: textSec,
                        value: _isOpenRequest,
                        onChanged: (v) => setState(() => _isOpenRequest = v),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _label('Post Details', textPri),
                    const SizedBox(height: 10),

                    // Post details card
                    _section(delay: 60,
                      child: _Card(isDark: isDark, cardBg: cardBg, border: border,
                        child: Column(children: [
                          TextFormField(
                            controller: _titleCtrl,
                            style: GoogleFonts.dmSans(color: textPri),
                            decoration: const InputDecoration(
                              labelText: 'Post Title',
                              hintText: 'e.g. Teaching Python basics',
                              prefixIcon: Icon(Icons.title_rounded, size: 20),
                            ),
                            validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 3,
                            style: GoogleFonts.dmSans(color: textPri),
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              hintText: 'Describe what you offer and need...',
                              alignLabelWithHint: true,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(bottom: 40),
                                child: Icon(Icons.description_outlined, size: 20),
                              ),
                            ),
                            validator: (v) => v == null || v.isEmpty ? 'Description is required' : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _skillOfferedCtrl,
                            style: GoogleFonts.dmSans(color: textPri),
                            decoration: const InputDecoration(
                              labelText: 'Skill You\'re Offering',
                              hintText: 'e.g. Python, Guitar, UI Design',
                              prefixIcon: Icon(Icons.star_outline_rounded, size: 20),
                            ),
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ]),
                      ),
                    ),

                    const SizedBox(height: 16),
                    _label('Exchange Type', textPri),
                    const SizedBox(height: 10),

                    // Exchange type card
                    _section(delay: 120,
                      child: _Card(isDark: isDark, cardBg: cardBg, border: border,
                        child: Column(children: [
                          Row(children: [
                            Expanded(child: _ExchangeTypeOption(
                              emoji: '⇌', title: 'Barter', subtitle: 'Skill for skill',
                              value: 'barter', selected: _exchangeType, surface: surface,
                              onTap: () => setState(() => _exchangeType = 'barter'),
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: _ExchangeTypeOption(
                              emoji: '🎁', title: 'Custom', subtitle: 'Money, treats...',
                              value: 'custom', selected: _exchangeType, surface: surface,
                              onTap: () => setState(() => _exchangeType = 'custom'),
                            )),
                          ]),
                          const SizedBox(height: 14),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, anim) =>
                                SizeTransition(sizeFactor: anim, child: child),
                            child: _exchangeType == 'barter'
                                ? TextFormField(
                                    key: const ValueKey('barter'),
                                    controller: _skillWantedCtrl,
                                    style: GoogleFonts.dmSans(color: textPri),
                                    decoration: const InputDecoration(
                                      labelText: 'Skill You Want in Return',
                                      hintText: 'e.g. Graphic Design, Spanish',
                                      prefixIcon: Icon(Icons.swap_horiz_rounded, size: 20),
                                    ),
                                    validator: (v) => _exchangeType == 'barter' && (v == null || v.isEmpty)
                                        ? 'Required for barter' : null,
                                  )
                                : TextFormField(
                                    key: const ValueKey('custom'),
                                    controller: _customOfferCtrl,
                                    style: GoogleFonts.dmSans(color: textPri),
                                    decoration: const InputDecoration(
                                      labelText: 'Your Custom Offer',
                                      hintText: 'e.g. ₹200, Coffee, Lunch',
                                      prefixIcon: Icon(Icons.card_giftcard_rounded, size: 20),
                                    ),
                                    validator: (v) => _exchangeType == 'custom' && (v == null || v.isEmpty)
                                        ? 'Required for custom offer' : null,
                                  ),
                          ),
                        ]),
                      ),
                    ),

                    const SizedBox(height: 16),
                    _label('Tags', textPri),
                    const SizedBox(height: 10),

                    // Tag chips
                    _section(delay: 180,
                      child: Wrap(
                        spacing: 8, runSpacing: 8,
                        children: _availableTags.map((tag) {
                          final sel = _tags.contains(tag);
                          return GestureDetector(
                            onTap: () => setState(() =>
                                sel ? _tags.remove(tag) : _tags.add(tag)),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: sel ? AppColors.primaryGradient : null,
                                color: sel ? null : cardBg,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                                border: Border.all(
                                  color: sel ? Colors.transparent : border,
                                  width: 1.5,
                                ),
                                boxShadow: sel ? [BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8, offset: const Offset(0, 2),
                                )] : [],
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                if (sel) ...[
                                  const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                                  const SizedBox(width: 4),
                                ],
                                Text(tag, style: GoogleFonts.dmSans(
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: sel ? Colors.white : textSec,
                                )),
                              ]),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 28),
                    _section(delay: 240,
                      child: GradientButton(
                        onPressed: _isLoading ? null : _submit,
                        isLoading: _isLoading,
                        label: 'Publish Skill Post',
                        icon: Icons.rocket_launch_rounded,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required Widget child, required int delay}) =>
      child.animate()
          .fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms)
          .slideY(begin: 0.08, delay: Duration(milliseconds: delay));

  Widget _label(String text, Color color) => Text(text,
      style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700,
          color: color, letterSpacing: 0.1));
}

// ── Sub-widgets extracted for clarity ─────────────────────────────────────────

class _Card extends StatelessWidget {
  final bool isDark;
  final Color cardBg, border;
  final Widget child;
  const _Card({required this.isDark, required this.cardBg,
      required this.border, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: border, width: 1),
      boxShadow: isDark ? null : AppShadows.card,
    ),
    child: child,
  );
}

class _ToggleCard extends StatelessWidget {
  final bool isDark, value;
  final Color cardBg, border, textPri, textSec;
  final ValueChanged<bool> onChanged;
  const _ToggleCard({required this.isDark, required this.value,
      required this.cardBg, required this.border,
      required this.textPri, required this.textSec,
      required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: value ? primary.withOpacity(0.5) : border,
          width: value ? 1.5 : 1,
        ),
        boxShadow: isDark ? null : AppShadows.card,
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withOpacity(isDark ? 0.20 : 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.help_outline_rounded,
              color: primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Open Request', style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w700, fontSize: 14, color: textPri)),
            Text('Post a help request for others to respond',
                style: GoogleFonts.dmSans(color: textSec, fontSize: 12)),
          ],
        )),
        Switch.adaptive(
          value: value, onChanged: onChanged,
          activeColor: primary,
        ),
      ]),
    );
  }
}

class _ExchangeTypeOption extends StatelessWidget {
  final String emoji, title, subtitle, value, selected;
  final Color surface;
  final VoidCallback onTap;
  const _ExchangeTypeOption({required this.emoji, required this.title,
      required this.subtitle, required this.value, required this.selected,
      required this.surface, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: isSelected ? [BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12, offset: const Offset(0, 4),
          )] : [],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          Text(title, style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w700, fontSize: 13,
            color: isSelected ? Colors.white : null,
          )),
          Text(subtitle, style: GoogleFonts.dmSans(
            fontSize: 11,
            color: isSelected ? Colors.white.withOpacity(0.8) : null,
          )),
        ]),
      ),
    );
  }
}