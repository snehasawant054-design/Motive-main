import 'dart:math';

class MotivationalQuote {
  final String text;
  final String author;

  const MotivationalQuote({required this.text, required this.author});
}

const List<MotivationalQuote> motivationalQuotes = [
  MotivationalQuote(
    text: 'You don\'t have to be positive all the time. It\'s okay to feel sad, angry, frustrated, or anxious. Having feelings doesn\'t make you weak.',
    author: 'Lori Deschene',
  ),
  MotivationalQuote(
    text: 'The greatest glory in living lies not in never falling, but in rising every time we fall.',
    author: 'Nelson Mandela',
  ),
  MotivationalQuote(
    text: 'You are not your illness. You have a name, a history, a personality. Staying yourself is part of the battle.',
    author: 'Julian Seifter',
  ),
  MotivationalQuote(
    text: 'Happiness can be found even in the darkest of times, if one only remembers to turn on the light.',
    author: 'J.K. Rowling',
  ),
  MotivationalQuote(
    text: 'Self-care is not selfish. You cannot serve from an empty vessel.',
    author: 'Eleanor Brown',
  ),
  MotivationalQuote(
    text: 'The only way out is through.',
    author: 'Robert Frost',
  ),
  MotivationalQuote(
    text: 'You are enough just as you are. Each emotion you feel, everything in your life, everything you do or do not do — it\'s all okay.',
    author: 'Lea Michele',
  ),
  MotivationalQuote(
    text: 'It\'s not the load that breaks you down, it\'s the way you carry it.',
    author: 'Lou Holtz',
  ),
  MotivationalQuote(
    text: 'What mental health needs is more sunlight, more candor, and more unashamed conversation.',
    author: 'Glenn Close',
  ),
  MotivationalQuote(
    text: 'There is hope, even when your brain tells you there isn\'t.',
    author: 'John Green',
  ),
  MotivationalQuote(
    text: 'Almost everything will work again if you unplug it for a few minutes, including you.',
    author: 'Anne Lamott',
  ),
  MotivationalQuote(
    text: 'You don\'t have to control your thoughts. You just have to stop letting them control you.',
    author: 'Dan Millman',
  ),
  MotivationalQuote(
    text: 'Healing takes time, and asking for help is a courageous step.',
    author: 'Mariska Hargitay',
  ),
  MotivationalQuote(
    text: 'Promise me you\'ll always remember: You\'re braver than you believe, stronger than you seem, and smarter than you think.',
    author: 'A.A. Milne',
  ),
  MotivationalQuote(
    text: 'Be gentle with yourself. You\'re doing the best you can.',
    author: 'Unknown',
  ),
  MotivationalQuote(
    text: 'You, yourself, as much as anybody in the entire universe, deserve your love and affection.',
    author: 'Buddha',
  ),
  MotivationalQuote(
    text: 'Mental health is not a destination, but a process. It\'s about how you drive, not where you\'re going.',
    author: 'Noam Shpancer',
  ),
  MotivationalQuote(
    text: 'Every day may not be good, but there\'s something good in every day.',
    author: 'Alice Morse Earle',
  ),
  MotivationalQuote(
    text: 'Your mental health is a priority. Your happiness is essential. Your self-care is a necessity.',
    author: 'Unknown',
  ),
  MotivationalQuote(
    text: 'In the middle of difficulty lies opportunity.',
    author: 'Albert Einstein',
  ),
  MotivationalQuote(
    text: 'Start where you are. Use what you have. Do what you can.',
    author: 'Arthur Ashe',
  ),
  MotivationalQuote(
    text: 'Tough times never last, but tough people do.',
    author: 'Robert H. Schuller',
  ),
  MotivationalQuote(
    text: 'The sun himself is weak when he first rises, and gathers strength and courage as the day gets on.',
    author: 'Charles Dickens',
  ),
  MotivationalQuote(
    text: 'Not all storms come to disrupt your life, some come to clear your path.',
    author: 'Paulo Coelho',
  ),
  MotivationalQuote(
    text: 'Sometimes the bravest thing you can do is ask for help.',
    author: 'Unknown',
  ),
  MotivationalQuote(
    text: 'Breathe. It\'s just a bad day, not a bad life.',
    author: 'Unknown',
  ),
  MotivationalQuote(
    text: 'What lies behind us and what lies before us are tiny matters compared to what lies within us.',
    author: 'Ralph Waldo Emerson',
  ),
  MotivationalQuote(
    text: 'The only person you should try to be better than is the person you were yesterday.',
    author: 'Unknown',
  ),
  MotivationalQuote(
    text: 'Take it one day at a time. You got this.',
    author: 'Unknown',
  ),
  MotivationalQuote(
    text: 'Stars can\'t shine without darkness.',
    author: 'D.H. Sidebottom',
  ),
];

/// Returns the quote of the day based on the current date.
MotivationalQuote getDailyQuote() {
  final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
  return motivationalQuotes[dayOfYear % motivationalQuotes.length];
}

/// Returns a random quote.
MotivationalQuote getRandomQuote() {
  return motivationalQuotes[Random().nextInt(motivationalQuotes.length)];
}
