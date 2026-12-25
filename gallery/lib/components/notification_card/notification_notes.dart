// Made-up apps and messages for the notification cards. No real app, name
// or message.
import 'package:denial_flutter_sdk/models.dart';

const _open = DesktopNotificationAction(key: 'default', label: 'Open');
const _reply = [
  DesktopNotificationAction(key: 'reply', label: 'Reply'),
  DesktopNotificationAction(key: 'read', label: 'Mark as read'),
];

/// A notification as an app sends it. [banner] pops up; the rest go
/// straight to the list. [stays] keeps a banner until it is hidden.
DesktopNotification _note(
  int id,
  String app,
  String title,
  String body, {
  required int minutesAgo,
  List<DesktopNotificationAction> actions = const [],
  bool banner = false,
  bool stays = false,
}) => DesktopNotification(
  id: id,
  sender: app,
  appName: app,
  appIcon: '',
  summary: title,
  body: body,
  actions: [...actions, _open],
  urgency: stays
      ? DesktopNotificationUrgency.critical
      : DesktopNotificationUrgency.normal,
  category: '',
  desktopEntry: '',
  imagePath: '',
  imageData: null,
  resident: false,
  transient: false,
  suppressSound: false,
  actionIcons: false,
  soundName: '',
  soundFile: '',
  x: 0,
  y: 0,
  hasPosition: false,
  progress: 0,
  hasProgress: false,
  expireTimeoutMs: banner ? -1 : 0,
  groupKey: app,
  timeMs: DateTime.now()
      .subtract(Duration(minutes: minutesAgo))
      .millisecondsSinceEpoch,
);

/// The most messages the group can hold.
const galleryMostMessages = 8;

const _messages = [
  'The seed trays are here, two of them are yours',
  'Can someone water the beans on Sunday?',
  'The gate code changed, ask at the shed',
  'Photos from the spring sale are up',
  'We need one more pair of hands for the compost',
  'The hose is mended',
  'Who has the long ladder?',
  'Meeting moved to the greenhouse',
];

/// One app's [count] messages, newest first; with one it is a single card.
List<DesktopNotification> galleryMessages({
  required int count,
  bool actions = true,
  bool long = false,
}) => [
  for (var i = 0; i < count; i++)
    _note(
      20 + i,
      long ? 'Allotment and Community Garden Messenger' : 'Potting Shed',
      long ? 'Lower meadow growers and Saturday volunteers' : 'Garden club',
      long
          ? '${_messages[i]}${_messages[i].endsWith('?') ? '' : '.'} If you cannot make it, leave a word at the '
                'shed before noon, so that we can find somebody else and '
                'nobody has to carry everything up the hill on their own.'
          : _messages[i],
      actions: actions ? _reply : const [],
      minutesAgo: 2 + i * 7,
    ),
];

/// A single notification with two actions of its own.
DesktopNotification galleryParcel({bool actions = true, bool long = false}) =>
    _note(
      10,
      'Parcelbird',
      long ? 'Your parcel is on its way and arrives today' : 'Arriving today',
      long
          ? 'Between 2 and 4 this afternoon. The driver has eleven stops '
                'before yours, and leaves it in the porch when nobody is in, '
                'as you asked the last time.'
          : 'Between 2 and 4 this afternoon.',
      actions: actions
          ? const [
              DesktopNotificationAction(key: 'track', label: 'Track'),
              DesktopNotificationAction(key: 'time', label: 'Change time'),
            ]
          : const [],
      minutesAgo: 0,
    );

/// A single notification with none.
DesktopNotification galleryBackup() => _note(
  11,
  'Lantern Backup',
  'Backup finished',
  '1,204 files copied.',
  minutesAgo: 64,
);

/// The message that pops up as a banner. It [stays] until it is hidden, or
/// leaves by itself after five seconds, as most do on the phone.
DesktopNotification galleryBanner({
  bool actions = true,
  bool long = false,
  bool stays = true,
}) => _note(
  30,
  'Potting Shed',
  long ? 'Lower meadow growers and Saturday volunteers' : 'Garden club',
  long
      ? 'The seed trays are here, two of them are yours. If you cannot make '
            'it, leave a word at the shed before noon, so that we can find '
            'somebody else.'
      : _messages.first,
  actions: actions ? _reply : const [],
  minutesAgo: 0,
  banner: true,
  stays: stays,
);
