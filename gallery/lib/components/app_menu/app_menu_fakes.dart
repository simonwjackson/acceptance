// What the home hold menu (HomeAppMenuLayer) needs from the shell, as
// stand-ins: home's interactions, the drag controller, and the services
// its rows reach (haptics, an app's details, hide, uninstall). The same
// shape as the fork's own test scene (plugins/denial_desktop/test/support/
// surface_scenes.dart, _hold). Nothing here changes the fork's code.
import 'package:denial_desktop/src/launcher/home_drag_controller.dart';
import 'package:denial_desktop/src/launcher/home_interactions.dart';
import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/system_services.dart'
    show HapticsService, hapticsServiceProvider;
import 'package:flutter/widgets.dart';

/// A row ran: what the gallery tells the reader instead of doing it.
typedef MenuRan = void Function(String what);

class _Host implements HomeGridHost {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The real drag controller; ending a drag only lets go of the app, as
/// the gallery has no grid to commit it to.
class GalleryDrag extends HomeDragController {
  GalleryDrag() : super(_Host());

  @override
  void abandon() => drag.value = null;
}

/// Home's interactions: each one closes the menu and says what it did.
class GalleryInteractions implements HomeInteractions {
  GalleryInteractions(this.ran);

  final MenuRan ran;

  @override
  final drag = GalleryDrag();
  @override
  final hiddenItems = ValueNotifier<Set<String>>(const {});
  @override
  bool get drawerEnabled => true;

  @override
  void dismissAppMenu(int pointer) => drag.drag.value = null;

  @override
  void launchAction(HomeGridItem app, DesktopAppAction action) {
    drag.drag.value = null;
    ran('Runs the shortcut “${action.name}”');
  }

  @override
  void openAppInfo(HomeGridItem app) {
    drag.drag.value = null;
    ran('Opens Settings on the app');
  }

  @override
  void removeFromHome(HomeGridItem app) {
    drag.drag.value = null;
    ran('Takes the app off home; the drawer keeps it');
  }

  @override
  void removeFromFolder(HomeGridItem app) {
    drag.drag.value = null;
    ran('Moves the app out of its folder');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Haptics implements HapticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// An app's entry: removable by its installer when [uninstallable].
class _Details implements DesktopAppDetailsReader {
  const _Details(this.uninstallable);
  final bool uninstallable;

  @override
  Future<DesktopAppDetails> load(DesktopApp app) async => uninstallable
      ? const DesktopAppDetails(
          installer: FlatpakInstaller('org.example.App', systemWide: false),
        )
      : DesktopAppDetails.none;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Pages implements AppStorePages {
  const _Pages();
  @override
  Future<AppStorePage?> find(DesktopAppInstaller? installer) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Uninstaller implements AppUninstaller {
  const _Uninstaller(this.ran);
  final MenuRan ran;
  @override
  Future<String?> uninstall(DesktopAppInstaller installer) async {
    ran('Uninstalls the app (second tap)');
    return 'gallery: nothing is removed';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Visibility implements DesktopAppVisibility {
  const _Visibility(this.ran);
  final MenuRan ran;
  @override
  Future<DesktopAppHiding> hide(DesktopApp app) async {
    ran('Hides the app from home, the drawer and search; Undo shows it again');
    throw StateError('gallery: nothing is hidden');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Grid extends HomeGridController {
  _Grid(this.app);
  final HomeGridItem app;
  @override
  Future<HomeGridState> build() async => HomeGridState(slots: [app], pages: 1);
}

/// The provider overrides one menu scene runs under.
List<Object> galleryMenuOverrides({
  required HomeGridItem app,
  required bool uninstallable,
  required MenuRan ran,
}) => [
  hapticsServiceProvider.overrideWithValue(_Haptics()),
  desktopAppDetailsReaderProvider.overrideWithValue(_Details(uninstallable)),
  appStorePagesProvider.overrideWithValue(const _Pages()),
  appUninstallerProvider.overrideWithValue(_Uninstaller(ran)),
  desktopAppVisibilityProvider.overrideWithValue(_Visibility(ran)),
  homeGridControllerProvider.overrideWith(() => _Grid(app)),
];

/// An app with [shortcuts] of its own; [longNames] gives them the longest
/// names a desktop entry might.
HomeGridItem galleryApp({required int shortcuts, bool longNames = false}) {
  const names = [
    'New Window',
    'New Private Window',
    'Open Profile',
    'Safe Mode',
  ];
  const long = [
    'Open a new private window in the background',
    'Start with every extension switched off',
    'Open the profile manager',
    'Import bookmarks and passwords from another browser',
  ];
  return HomeGridItem.app(
    DesktopApp(
      id: 'firefox.desktop',
      name: 'Firefox',
      exec: 'firefox',
      desktopPath: '/usr/share/applications/firefox.desktop',
      categories: const [],
      actions: [
        for (var i = 0; i < shortcuts; i++)
          DesktopAppAction(
            id: 'a$i',
            name: (longNames ? long : names)[i % 4],
            exec: 'firefox',
          ),
      ],
    ),
  );
}
