import 'package:material_ui/material_ui.dart';

/// Bakımı bırakılan rflutter_alert paketinin bu projede kullanılan kısmı:
/// başlık, açıklama, kapatma simgesi, içerik ve düğmelerden oluşan pencere.
class Alert {
  Alert({
    required this.context,
    required this.title,
    this.desc,
    required this.closeIcon,
    required this.content,
    required this.buttons,
  });

  final BuildContext context;
  final String title;
  final String? desc;
  final Widget closeIcon;
  final Widget content;
  final List<DialogButton> buttons;

  Future<void> show() {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: const Color(0xDD000000),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
      // Geri tuşu pencereyi kapatmaz; kapatma simgesi ve düğmeler kapatır.
      pageBuilder: (context, animation, secondaryAnimation) => PopScope<void>(
        canPop: false,
        child: Center(
          child: SingleChildScrollView(child: _pencere(context)),
        ),
      ),
    );
  }

  Widget _pencere(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: const BorderSide(color: Colors.blueGrey),
      ),
      titlePadding: EdgeInsets.zero,
      title: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 10, 10, 0),
            child: Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: closeIcon,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(top: 15, bottom: desc == null ? 0 : 10),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 22.0),
                  ),
                ),
                if (desc != null)
                  Text(
                    desc!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: 18.0),
                  ),
                content,
              ],
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.all(20.0),
      content: Row(
        children: <Widget>[
          for (final button in buttons) Expanded(child: button),
        ],
      ),
    );
  }
}

class DialogButton extends StatelessWidget {
  const DialogButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.radius = const BorderRadius.all(Radius.circular(6)),
  });

  final Widget child;
  final VoidCallback onPressed;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(6),
      height: 40.0,
      child: Material(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Center(child: child),
        ),
      ),
    );
  }
}
