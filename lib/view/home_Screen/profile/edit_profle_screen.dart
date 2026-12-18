import 'dart:io';

import 'package:emart_app/Widget_common/app_cached_image.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/controller/profile_controller.dart';
import 'package:emart_app/view/auth_screen/auth_widgets.dart';
import 'package:emart_app/view/home_Screen/bottom_nav_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EditScreen extends StatefulWidget {
  final dynamic data;
  const EditScreen({super.key, this.data});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final ProfileController controller = Get.find<ProfileController>();
  bool _obscureOld = true;
  bool _obscureNew = true;

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    final newName = controller.nameController.text.trim();
    final oldPass = controller.oldpassController.text;
    final newPass = controller.newpassController.text;

    if (newName.isEmpty) {
      VxToast.show(context, msg: 'Please enter your name');
      return;
    }

    controller.isLoading(true);
    try {
      if (controller.profileImg.value.isNotEmpty) {
        await controller.uploadImage();
      } else {
        controller.profileImgLink = '${widget.data['imageUrl'] ?? ''}';
      }

      final wantsPasswordChange = oldPass.isNotEmpty || newPass.isNotEmpty;
      if (wantsPasswordChange) {
        if (widget.data['password'] != oldPass) {
          if (mounted) VxToast.show(context, msg: 'Wrong old password');
          controller.isLoading(false);
          return;
        }
        if (newPass.length < 6) {
          if (mounted) {
            VxToast.show(
              context,
              msg: 'New password must be at least 6 characters',
            );
          }
          controller.isLoading(false);
          return;
        }
        await controller.changeAuthPass(
          email: widget.data['email'],
          password: oldPass,
          newPassword: newPass,
        );
      }

      await controller.updateProfile(
        imgUrl: controller.profileImgLink,
        password: wantsPasswordChange ? newPass : widget.data['password'],
        name: newName,
      );
      if (!mounted) return;
      VxToast.show(context, msg: 'Profile Updated');
      Get.offAll(() => BottomNavScreen());
    } catch (e) {
      if (mounted) VxToast.show(context, msg: e.toString());
      controller.isLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final existingImg = '${widget.data['imageUrl'] ?? ''}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Material(
                    color: colorScheme.surfaceContainerLowest,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Get.back(),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: const Icon(LucideIcons.arrowLeft, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Edit Profile',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    // Avatar Picker
                    Obx(() {
                      final pickedPath = controller.profileImg.value;
                      Widget avatar;
                      if (pickedPath.isNotEmpty) {
                        avatar = Image.file(
                          File(pickedPath),
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        );
                      } else if (existingImg.isNotEmpty) {
                        avatar = AppCachedImage(
                          imageUrl: existingImg,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        );
                      } else {
                        avatar = Image.asset(
                          imgProfile2,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        );
                      }

                      return GestureDetector(
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          controller.changeImage(context);
                        },
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colorScheme.primary,
                                  width: 2,
                                ),
                              ),
                              child: ClipOval(child: avatar),
                            ),
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colorScheme.surface,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  LucideIcons.camera,
                                  size: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Text(
                      'Tap photo to change',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Form Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: controller.nameController,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: nameHint,
                              prefixIcon: LucideIcons.user,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '$oldPass (optional)',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: controller.oldpassController,
                            obscureText: _obscureOld,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: passwordHint,
                              prefixIcon: LucideIcons.lock,
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscureOld = !_obscureOld),
                                icon: Icon(
                                  _obscureOld
                                      ? LucideIcons.eye
                                      : LucideIcons.eyeOff,
                                  size: 19,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '$newPass (optional)',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: controller.newpassController,
                            obscureText: _obscureNew,
                            textInputAction: TextInputAction.done,
                            decoration: authInputDecoration(
                              context,
                              hintText: passwordHint,
                              prefixIcon: LucideIcons.lockKeyhole,
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscureNew = !_obscureNew),
                                icon: Icon(
                                  _obscureNew
                                      ? LucideIcons.eye
                                      : LucideIcons.eyeOff,
                                  size: 19,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 240.ms).slideY(
                          begin: 0.03,
                          end: 0,
                          duration: 240.ms,
                        ),
                  ],
                ),
              ),
            ),

            // Save Button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Obx(
                () => ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: controller.isLoading.value ? null : _saveProfile,
                  icon: controller.isLoading.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons.check, size: 18),
                  label: Text(
                    controller.isLoading.value ? 'Saving...' : 'Save Changes',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
