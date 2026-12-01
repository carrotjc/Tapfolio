/// One extra link on a portfolio, with a title the user types themselves.
///   PortfolioLink(title: 'GitHub', url: 'https://github.com/alex')
///
/// A portfolio has a list of these (0 to [maxPortfolioLinks]).
class PortfolioLink {
  const PortfolioLink({required this.title, required this.url});

  final String title;
  final String url;

  /// Saved in Firestore as a small map inside the portfolio document.
  Map<String, String> toMap() => {'title': title, 'url': url};

  /// Reads one link back. Returns null if the data is broken, so one bad
  /// entry never stops the whole portfolio from loading.
  static PortfolioLink? fromMap(Object? data) {
    if (data is! Map) return null;
    final title = data['title'];
    final url = data['url'];
    if (title is! String || url is! String) return null;
    return PortfolioLink(title: title, url: url);
  }
}

/// Most links one portfolio can have (keeps the page tidy).
const maxPortfolioLinks = 5;
