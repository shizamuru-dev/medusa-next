import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  @override
  void initState() {
    super.initState();
    _groupNumberController = TextEditingController();
    _serverAddressController = TextEditingController();
  }

  @override
  void dispose() {
    _groupNumberController.dispose();
    _serverAddressController.dispose();
    _groupFocusNode.dispose();
    _serverFocusNode.dispose();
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
                _buildServerAddressSection(context, state),
                const SizedBox(height: 32),
                _buildGroupNumberSection(context, state),
              ],
            ),
          ),
        );
      },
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
              DropdownMenuItem(value: ThemeMode.system, child: Text('Системная')),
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
