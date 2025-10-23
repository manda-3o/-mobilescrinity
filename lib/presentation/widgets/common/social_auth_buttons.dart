import 'package:flutter/material.dart';
import 'package:scrinite/presentation/widgets/common/image_with_placeholder.dart';

class SocialAuthButtons extends StatelessWidget {
  final VoidCallback? onGooglePressed;
  final VoidCallback? onFacebookPressed;
  final VoidCallback? onGitHubPressed;

  const SocialAuthButtons({
    Key? key,
    this.onGooglePressed,
    this.onFacebookPressed,
    this.onGitHubPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Sign in with Google',
          icon: ImageWithPlaceholder.asset('assets/icons/google.png',
              width: 24, height: 24),
          onPressed: onGooglePressed,
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Sign in with Facebook',
          icon: ImageWithPlaceholder.asset('assets/icons/facebook.png',
              width: 24, height: 24),
          onPressed: onFacebookPressed,
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Sign in with GitHub',
          icon: ImageWithPlaceholder.asset('assets/icons/icon_placeholder.png',
              width: 24, height: 24),
          onPressed: onGitHubPressed,
        ),
      ],
    );
  }
}
