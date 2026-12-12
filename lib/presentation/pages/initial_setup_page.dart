import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/dio_client.dart';
import '../blocs/app/app_bloc.dart';

class InitialSetupPage extends StatefulWidget {
  const InitialSetupPage({super.key});

  @override
  State<InitialSetupPage> createState() => _InitialSetupPageState();
}

class _InitialSetupPageState extends State<InitialSetupPage> {
  late TextEditingController _groupNumberController;
  late TextEditingController _serverAddressController;
  bool _expandAdditional = false;

  @override
  void initState() {
    super.initState();
    _groupNumberController = TextEditingController();
    _serverAddressController = TextEditingController(
      text: defaultServerAddress,
    );
    _groupNumberController.addListener(_onTextChanged);
    _serverAddressController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _groupNumberController.removeListener(_onTextChanged);
    _serverAddressController.removeListener(_onTextChanged);
    _groupNumberController.dispose();
    _serverAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Начальная настройка',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              const Text(
                'Добро пожаловать!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              _buildGroupNumberField(),
              const SizedBox(height: 8),
              Text(
                'Например: 12345678',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _buildAdditionalSection(),
              const SizedBox(height: 48),
              _buildContinueButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupNumberField() {
    return TextField(
      controller: _groupNumberController,
      keyboardType: TextInputType.number,
      maxLength: 8,
      decoration: InputDecoration(
        labelText: 'Номер группы (8 цифр)',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(width: 2),
        ),
        counterText: '',
      ),
    );
  }

  Widget _buildAdditionalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _expandAdditional = !_expandAdditional;
            });
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Дополнительно',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              Icon(_expandAdditional ? Icons.expand_less : Icons.expand_more),
            ],
          ),
        ),
        if (_expandAdditional) ...[
          const SizedBox(height: 20),
          const Text('Адрес сервера', style: TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          TextField(
            controller: _serverAddressController,
            decoration: InputDecoration(
              hintText: defaultServerAddress,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Оставьте по умолчанию, если не уверены',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _groupNumberController.text.length == 8
            ? () {
                context.read<AppBloc>().add(
                  SetGroupNumber(_groupNumberController.text),
                );
                context.read<AppBloc>().add(
                  SetServerAddress(_serverAddressController.text),
                );
                // Navigate to schedule page
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          disabledBackgroundColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.38),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Продолжить',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
