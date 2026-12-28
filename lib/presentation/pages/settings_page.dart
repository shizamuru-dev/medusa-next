import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/service_locator.dart';
import '../../data/services/mail_service.dart';
import '../../data/services/push_service.dart';
import '../blocs/app/app_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _groupNumberController;
  late TextEditingController _serverAddressController;
  final FocusNode _groupFocusNode = FocusNode();
  final FocusNode _serverFocusNode = FocusNode();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _mailBusy = false;
  bool _notificationsAllowed = true;

  @override
  void initState() {
    super.initState();
    _groupNumberController = TextEditingController();
    _serverAddressController = TextEditingController();
    _refreshNotificationPermission();
  }

  Future<void> _refreshNotificationPermission() async {
    final allowed = await getIt<PushService>().hasPermission();
    if (mounted) {
      setState(() => _notificationsAllowed = allowed);
    }
  }

  @override
  void dispose() {
    _groupNumberController.dispose();
    _serverAddressController.dispose();
    _groupFocusNode.dispose();
    _serverFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        if (_groupNumberController.text != state.groupNumber &&
            !_groupFocusNode.hasFocus) {
          _groupNumberController.text = state.groupNumber;
        }
        if (_serverAddressController.text != state.serverAddress &&
            !_serverFocusNode.hasFocus) {
          _serverAddressController.text = state.serverAddress;
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Настройки'),
            centerTitle: false,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
            actions: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildThemeSection(context, state),
                const SizedBox(height: 32),
                _buildColorSchemeSection(context, state),
                const SizedBox(height: 32),
                _buildAutoThemeSection(context, state),
                const SizedBox(height: 32),
                _buildGroupNumberSection(context, state),
                const SizedBox(height: 32),
                _buildAdvancedSection(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _changeMail({required bool disconnect}) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!disconnect &&
        (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ||
            password.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректную почту и пароль')),
      );
      return;
    }
    setState(() => _mailBusy = true);
    var pushConnected = false;
    try {
      final service = getIt<MailService>();
      if (disconnect) {
        await service.disconnect();
      } else {
        final push = getIt<PushService>();
        String? token;
        try {
          token = await push.requestToken();
        } catch (_) {
          // Mail can still be connected if Firebase is temporarily unavailable.
        }
        await service.connect(email, password, fcmToken: token);
        pushConnected = token != null;
        if (mounted) _passwordController.clear();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            disconnect
                ? 'Почта отключена'
                : pushConnected
                ? 'Почта и уведомления подключены'
                : 'Почта подключена. Уведомления не включены.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Не удалось выполнить запрос. Проверьте данные и подключение к серверу.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _mailBusy = false);
    }
  }

  Future<void> _enablePush() async {
    setState(() => _mailBusy = true);
    String message;
    try {
      final push = getIt<PushService>();
      if (!push.available) {
        message = 'Firebase не настроен для этого устройства';
      } else {
        final token = await push.requestToken();
        if (token == null) {
          message = 'Разрешите уведомления в настройках устройства';
        } else {
          await getIt<MailService>().registerDevice(token);
          message = 'Уведомления подключены';
        }
      }
    } catch (_) {
      message = 'Не удалось подключить уведомления. Попробуйте ещё раз.';
    } finally {
      if (mounted) setState(() => _mailBusy = false);
    }
    await _refreshNotificationPermission();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _buildMailSection(AppState state) {
    final email = getIt<MailService>().connectedEmail(state.serverAddress);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Почтовые уведомления',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (email != null) ...[
          Text('Подключена почта: $email'),
          if (!_notificationsAllowed) ...[
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: _mailBusy ? null : _enablePush,
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Включить уведомления'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _mailBusy ? null : () => _changeMail(disconnect: true),
            child: const Text('Отключить почту'),
          ),
        ] else ...[
          const Text('Подключите почтовый ящик и разрешите уведомления.'),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            enabled: !_mailBusy,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Электронная почта',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            enabled: !_mailBusy,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Пароль почты',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _mailBusy ? null : () => _changeMail(disconnect: false),
            child: const Text('Подключить почту'),
          ),
        ],
        if (_mailBusy) const LinearProgressIndicator(),
      ],
    );
  }

  Widget _buildThemeSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Тема оформления',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Выберите предпочитаемую тему',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<ThemeMode>(
            value: state.themeMode,
            isExpanded: true,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: ThemeMode.light, child: Text('Светлая')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Тёмная')),
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text('Системная'),
              ),
            ],
            onChanged: (themeMode) {
              if (themeMode != null) {
                context.read<AppBloc>().add(SetTheme(themeMode));
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildColorSchemeSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Цветовая схема',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Выберите предпочитаемую цветовую схему',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: AppColorScheme.values.map((scheme) {
            final isSelected = state.colorScheme == scheme;
            return _buildColorSchemeOption(context, scheme, isSelected);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorSchemeOption(
    BuildContext context,
    AppColorScheme scheme,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        context.read<AppBloc>().add(SetColorScheme(scheme));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 24, backgroundColor: scheme.primaryColor),
            const SizedBox(height: 12),
            Text(
              scheme.displayName,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoThemeSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Авто-тема',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Автоматически следовать системной теме',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Следовать системной теме'),
            Switch(
              value: state.useSystemTheme,
              onChanged: (value) {
                context.read<AppBloc>().add(
                  SetTheme(value ? ThemeMode.system : ThemeMode.light),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdvancedSection(BuildContext context, AppState state) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.tune),
        title: const Text(
          'Расширенные настройки',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 20),
          _buildServerAddressSection(context, state),
          const SizedBox(height: 32),
          _buildMailSection(state),
        ],
      ),
    );
  }

  Widget _buildServerAddressSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Адрес API сервера',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Укажите адрес вашего API сервера (например: http://10.0.2.2:8000/api)',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _serverAddressController,
          focusNode: _serverFocusNode,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            hintText: 'http://localhost:8000/api',
            suffixIcon: _serverAddressController.text != state.serverAddress
                ? IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: () {
                      context.read<AppBloc>().add(
                        SetServerAddress(_serverAddressController.text),
                      );
                    },
                  )
                : null,
          ),
          onChanged: (value) {
            setState(() {});
          },
          onSubmitted: (value) {
            context.read<AppBloc>().add(SetServerAddress(value));
          },
        ),
      ],
    );
  }

  Widget _buildGroupNumberSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Номер группы',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Введите 8-значный номер вашей группы',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _groupNumberController,
          focusNode: _groupFocusNode,
          keyboardType: TextInputType.number,
          maxLength: 8,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            counterText: '',
          ),
          onChanged: (value) {
            context.read<AppBloc>().add(SetGroupNumber(value));
          },
        ),
      ],
    );
  }
}
