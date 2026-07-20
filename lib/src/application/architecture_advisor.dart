/// Pure advisory rules for template + state-management pairings.
///
/// The tool never blocks a combination — MVC/MVVM are orthogonal to the state
/// management *mechanism*, real teams mix them, and custom templates are free
/// form. But some pairings are conceptual mismatches (the pattern's own layer
/// already *is* the state layer), so we surface a short, non-blocking note that
/// points at the more idiomatic choice and then proceed.
class ArchitectureAdvisor {
  const ArchitectureAdvisor._();

  /// Returns an advisory message for pairing [templateName] with the state
  /// management named [smName], or null when the pairing is idiomatic (or the
  /// template is unknown/custom, where we make no assumptions).
  static String? advise(String templateName, String smName) {
    final sm = smName.toLowerCase();
    switch (templateName) {
      case 'MVC':
        // MVC's Controller is its state layer; GetX (a real controller),
        // Provider and Riverpod fit that role. BLoC/Cubit are a separate
        // event-driven pattern.
        if (sm == 'bloc' || sm == 'cubit') {
          return "MVC's Controller is already its state layer, and $sm is an "
              'event-driven pattern rather than a controller. GetX (or a '
              'Provider/Riverpod controller) is the more natural fit for MVC. '
              'Generating under controllers/ anyway.';
        }
        return null;
      case 'MVVM':
        // MVVM's ViewModel is canonically a ChangeNotifier (Provider) or a
        // Riverpod Notifier. BLoC/Cubit and GetX model the layer differently.
        if (sm == 'bloc' || sm == 'cubit') {
          return "MVVM's ViewModel is typically a ChangeNotifier (Provider) or "
              'a Riverpod Notifier; $sm is a different, event-driven pattern. '
              'Generating under viewmodels/ anyway.';
        }
        if (sm == 'getx') {
          return 'GetX is a full framework with its own controller model rather '
              'than a ViewModel. Provider or Riverpod fit the MVVM ViewModel '
              'role better. Generating under viewmodels/ anyway.';
        }
        return null;
      default:
        // Clean, CLEAN_SIMPLE and custom templates keep state management in a
        // dedicated presentation folder; every option is idiomatic.
        return null;
    }
  }
}
