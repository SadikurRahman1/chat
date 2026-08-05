import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:minimal_messenger/bloc/theme_bloc.dart';
import 'package:minimal_messenger/bloc/theme_event.dart';
import 'package:minimal_messenger/bloc/theme_state.dart';
import 'package:minimal_messenger/theme/theme_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool switchResult = ThemeManager.readTheme();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Settings"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          final bool isDark = state is ThemeInitState ? state.isDark : switchResult;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: Theme.of(context).colorScheme.secondary,
                child: SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  title: const Text("Dark Mode"),
                  subtitle: const Text("Use a darker messenger-style palette"),
                  value: isDark,
                  onChanged: (value) {
                    setState(() {
                      switchResult = value;
                    });
                    context.read<ThemeBloc>().add(ThemeChanged(value));
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
