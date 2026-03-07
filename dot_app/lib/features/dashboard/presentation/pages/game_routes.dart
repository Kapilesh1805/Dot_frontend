class GameRoutes {
  static const String alphabets = '/games/alphabets';
  static const String numbers = '/games/numbers';
  static const String bodyParts = '/games/body-parts';
  static const String colors = '/games/colors';
  static const String shapes = '/games/shapes';
  static const String flashCards = '/games/flash-cards';
  static const String adl = '/games/adl';
  static const String coloring = '/games/coloring';
  static const String matching = '/games/matching';
  static const String puzzles = '/games/puzzles';
  static const String starGames = '/games/star-games';
  static const String identifying = '/games/identifying';

  static String? routeForActivity(String activityName) {
    switch (activityName.trim().toLowerCase()) {
      case 'alphabets':
      case 'alphabet':
        return alphabets;
      case 'numbers':
      case 'number':
        return numbers;
      case 'body parts':
      case 'bodyparts':
      case 'body part':
        return bodyParts;
      case 'colors':
        return colors;
      case 'shapes':
        return shapes;
      case 'flash cards':
      case 'flashcards':
        return flashCards;
      case 'adl':
        return adl;
      case 'coloring':
        return coloring;
      case 'matching':
        return matching;
      case 'puzzles':
        return puzzles;
      case 'star games':
        return starGames;
      case 'identifying':
        return identifying;
      default:
        return null;
    }
  }
}
