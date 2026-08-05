import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:minimal_messenger/bloc/theme_event.dart';
import 'package:minimal_messenger/bloc/theme_state.dart';
import 'package:minimal_messenger/theme/theme_manager.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeInitState(ThemeManager.readTheme())) {
    on<ThemeChanged>(
      (event, emit) async {
        await ThemeManager.saveTheme(event.isDark);
        emit(ThemeInitState(event.isDark));
      },
    );
  }
}
