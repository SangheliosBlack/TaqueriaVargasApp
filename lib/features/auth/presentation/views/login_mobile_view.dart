import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/features/shared/presentation/widgets/widgets.dart';
import 'package:gap/gap.dart';

import '../widgets/widgets.dart';

class LoginMobileView extends ConsumerWidget {
  const LoginMobileView({super.key});

  @override
  Widget build(BuildContext context, ref) {
    //realmService.write(object:user);

    return Stack(
      children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 30,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 60,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GoogleSignInButton(),
                      OrLabel(),
                      InputText(
                        labelText: 'Numero de teléfono',
                        icon: BootstrapIcons.envelope_at,
                      ),
                      const Gap(20),
                      InputText(
                        labelText: 'Contraseña',
                        icon: BootstrapIcons.key,
                      ),
                      RememberMe(),
                      ConfirmButton(),
                      RegisterAccountButton(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
