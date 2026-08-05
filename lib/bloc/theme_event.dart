abstract class ThemeEvent {}

class ThemeChanged extends ThemeEvent {
	ThemeChanged(this.isDark);

	final bool isDark;
}
