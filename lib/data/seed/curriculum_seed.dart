// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import '../models/lesson_item.dart';
import '../models/schedule_and_badge.dart';

/// Static, zero-network curriculum content matching all three source documents:
/// Alphabets (A–Z), Numbers (1–10), Shapes (6), Pre-writing Lines (6),
/// Poems (5), Colors (6), and Milestone Badges (8).
class CurriculumSeed {
  CurriculumSeed._();

  static const List<LessonItem> alphabets = <LessonItem>[
    LessonItem(key: 'alphabet_A', module: 'alphabets', symbol: 'A', title: 'A', speakText: 'A is for Apple and Airplane', hint: 'Draw a mountain peak, then a bridge across.', wordPrimary: 'Apple', wordSecondary: 'Airplane'),
    LessonItem(key: 'alphabet_B', module: 'alphabets', symbol: 'B', title: 'B', speakText: 'B is for Ball and Butterfly', hint: 'Straight line down, then two soft bumps.', wordPrimary: 'Ball', wordSecondary: 'Butterfly'),
    LessonItem(key: 'alphabet_C', module: 'alphabets', symbol: 'C', title: 'C', speakText: 'C is for Cat and Cloud', hint: 'Curve gently from top right to bottom right.', wordPrimary: 'Cat', wordSecondary: 'Cloud'),
    LessonItem(key: 'alphabet_D', module: 'alphabets', symbol: 'D', title: 'D', speakText: 'D is for Dog and Drum', hint: 'Straight line down, then one big curve.', wordPrimary: 'Dog', wordSecondary: 'Drum'),
    LessonItem(key: 'alphabet_E', module: 'alphabets', symbol: 'E', title: 'E', speakText: 'E is for Elephant and Egg', hint: 'Line down, then three little shelves.', wordPrimary: 'Elephant', wordSecondary: 'Egg'),
    LessonItem(key: 'alphabet_F', module: 'alphabets', symbol: 'F', title: 'F', speakText: 'F is for Fish and Flower', hint: 'Line down, then two little shelves on top.', wordPrimary: 'Fish', wordSecondary: 'Flower'),
    LessonItem(key: 'alphabet_G', module: 'alphabets', symbol: 'G', title: 'G', speakText: 'G is for Grapes and Giraffe', hint: 'Curve like C, then tuck a little step inside.', wordPrimary: 'Grapes', wordSecondary: 'Giraffe'),
    LessonItem(key: 'alphabet_H', module: 'alphabets', symbol: 'H', title: 'H', speakText: 'H is for Hat and House', hint: 'Two tall walls and a bridge across the middle.', wordPrimary: 'Hat', wordSecondary: 'House'),
    LessonItem(key: 'alphabet_I', module: 'alphabets', symbol: 'I', title: 'I', speakText: 'I is for Ice cream and Igloo', hint: 'One tall line down, with a tiny hat and shoes.', wordPrimary: 'Ice Cream', wordSecondary: 'Igloo'),
    LessonItem(key: 'alphabet_J', module: 'alphabets', symbol: 'J', title: 'J', speakText: 'J is for Juice and Jellyfish', hint: 'Line down and curve up like a gentle hook.', wordPrimary: 'Juice', wordSecondary: 'Jellyfish'),
    LessonItem(key: 'alphabet_K', module: 'alphabets', symbol: 'K', title: 'K', speakText: 'K is for Kite and Key', hint: 'Line down, then two slanted kicks from the middle.', wordPrimary: 'Kite', wordSecondary: 'Key'),
    LessonItem(key: 'alphabet_L', module: 'alphabets', symbol: 'L', title: 'L', speakText: 'L is for Lion and Leaf', hint: 'Line down, then slide to the right.', wordPrimary: 'Lion', wordSecondary: 'Leaf'),
    LessonItem(key: 'alphabet_M', module: 'alphabets', symbol: 'M', title: 'M', speakText: 'M is for Moon and Mango', hint: 'Up, dip down to the middle, up again, and down.', wordPrimary: 'Moon', wordSecondary: 'Mango'),
    LessonItem(key: 'alphabet_N', module: 'alphabets', symbol: 'N', title: 'N', speakText: 'N is for Nest and Notebook', hint: 'Up, slide diagonally down, then straight up.', wordPrimary: 'Nest', wordSecondary: 'Notebook'),
    LessonItem(key: 'alphabet_O', module: 'alphabets', symbol: 'O', title: 'O', speakText: 'O is for Orange and Owl', hint: 'Go all the way around in one smooth circle.', wordPrimary: 'Orange', wordSecondary: 'Owl'),
    LessonItem(key: 'alphabet_P', module: 'alphabets', symbol: 'P', title: 'P', speakText: 'P is for Penguin and Pear', hint: 'Line down, then one small loop on top.', wordPrimary: 'Penguin', wordSecondary: 'Pear'),
    LessonItem(key: 'alphabet_Q', module: 'alphabets', symbol: 'Q', title: 'Q', speakText: 'Q is for Queen and Quilt', hint: 'Draw an O, then add a tiny tail.', wordPrimary: 'Queen', wordSecondary: 'Quilt'),
    LessonItem(key: 'alphabet_R', module: 'alphabets', symbol: 'R', title: 'R', speakText: 'R is for Rainbow and Rabbit', hint: 'Draw a P, then add one slanted leg.', wordPrimary: 'Rainbow', wordSecondary: 'Rabbit'),
    LessonItem(key: 'alphabet_S', module: 'alphabets', symbol: 'S', title: 'S', speakText: 'S is for Sun and Star', hint: 'Curve left, then gently curve back right.', wordPrimary: 'Sun', wordSecondary: 'Star'),
    LessonItem(key: 'alphabet_T', module: 'alphabets', symbol: 'T', title: 'T', speakText: 'T is for Tree and Train', hint: 'Flat roof on top, then straight line down.', wordPrimary: 'Tree', wordSecondary: 'Train'),
    LessonItem(key: 'alphabet_U', module: 'alphabets', symbol: 'U', title: 'U', speakText: 'U is for Umbrella and Unicorn', hint: 'Go down, smile at the bottom, and go back up.', wordPrimary: 'Umbrella', wordSecondary: 'Unicorn'),
    LessonItem(key: 'alphabet_V', module: 'alphabets', symbol: 'V', title: 'V', speakText: 'V is for Violin and Van', hint: 'Slant down to a point, then slant back up.', wordPrimary: 'Violin', wordSecondary: 'Van'),
    LessonItem(key: 'alphabet_W', module: 'alphabets', symbol: 'W', title: 'W', speakText: 'W is for Whale and Water', hint: 'Down, up, down, up like gentle waves.', wordPrimary: 'Whale', wordSecondary: 'Water'),
    LessonItem(key: 'alphabet_X', module: 'alphabets', symbol: 'X', title: 'X', speakText: 'X is for Xylophone and Box', hint: 'Cross two slanted lines right in the middle.', wordPrimary: 'Xylophone', wordSecondary: 'X-Ray'),
    LessonItem(key: 'alphabet_Y', module: 'alphabets', symbol: 'Y', title: 'Y', speakText: 'Y is for Yellow and Yo-yo', hint: 'Two tiny arms meet, then straight stem down.', wordPrimary: 'Yellow', wordSecondary: 'Yo-yo'),
    LessonItem(key: 'alphabet_Z', module: 'alphabets', symbol: 'Z', title: 'Z', speakText: 'Z is for Zebra and Zipper', hint: 'Across the top, slide down, across the bottom.', wordPrimary: 'Zebra', wordSecondary: 'Zipper'),
  ];

  static const List<LessonItem> numbers = <LessonItem>[
    LessonItem(key: 'number_1', module: 'numbers', symbol: '1', title: '1 — One', speakText: 'One. Count one dot.', hint: 'One straight line from top to bottom.', wordPrimary: 'One Dot', countValue: 1),
    LessonItem(key: 'number_2', module: 'numbers', symbol: '2', title: '2 — Two', speakText: 'Two. Count two dots.', hint: 'Curve over, slant down, then slide right.', wordPrimary: 'Two Dots', countValue: 2),
    LessonItem(key: 'number_3', module: 'numbers', symbol: '3', title: '3 — Three', speakText: 'Three. Count three dots.', hint: 'Two gentle rounded bumps stacked together.', wordPrimary: 'Three Dots', countValue: 3),
    LessonItem(key: 'number_4', module: 'numbers', symbol: '4', title: '4 — Four', speakText: 'Four. Count four dots.', hint: 'Down, across, then one tall line straight down.', wordPrimary: 'Four Dots', countValue: 4),
    LessonItem(key: 'number_5', module: 'numbers', symbol: '5', title: '5 — Five', speakText: 'Five. Count five dots.', hint: 'Across top, short line down, then round belly.', wordPrimary: 'Five Dots', countValue: 5),
    LessonItem(key: 'number_6', module: 'numbers', symbol: '6', title: '6 — Six', speakText: 'Six. Count six dots.', hint: 'Curve down and tuck a small circle at the bottom.', wordPrimary: 'Six Dots', countValue: 6),
    LessonItem(key: 'number_7', module: 'numbers', symbol: '7', title: '7 — Seven', speakText: 'Seven. Count seven dots.', hint: 'Line across the top, then slant straight down.', wordPrimary: 'Seven Dots', countValue: 7),
    LessonItem(key: 'number_8', module: 'numbers', symbol: '8', title: '8 — Eight', speakText: 'Eight. Count eight dots.', hint: 'Make an S shape, then curve back up to close.', wordPrimary: 'Eight Dots', countValue: 8),
    LessonItem(key: 'number_9', module: 'numbers', symbol: '9', title: '9 — Nine', speakText: 'Nine. Count nine dots.', hint: 'Small circle on top, then straight line down.', wordPrimary: 'Nine Dots', countValue: 9),
    LessonItem(key: 'number_10', module: 'numbers', symbol: '10', title: '10 — Ten', speakText: 'Ten. Count ten dots.', hint: 'Draw a 1 first, then a round 0 beside it.', wordPrimary: 'Ten Dots', countValue: 10),
  ];

  static const List<LessonItem> shapes = <LessonItem>[
    LessonItem(key: 'shape_circle', module: 'shapes', symbol: '○', title: 'Circle', speakText: 'Circle. A smooth round shape like a ball.', hint: 'Trace slowly all the way around.', wordPrimary: 'Ball', wordSecondary: 'Clock', shapeId: 'circle'),
    LessonItem(key: 'shape_triangle', module: 'shapes', symbol: '△', title: 'Triangle', speakText: 'Triangle. Three sides and three corners.', hint: 'Start at the top, go down left, across, and back up.', wordPrimary: 'Slice', wordSecondary: 'Roof', shapeId: 'triangle'),
    LessonItem(key: 'shape_square', module: 'shapes', symbol: '□', title: 'Square', speakText: 'Square. Four equal sides.', hint: 'Across, down, back across, and up.', wordPrimary: 'Window', wordSecondary: 'Block', shapeId: 'square'),
    LessonItem(key: 'shape_rectangle', module: 'shapes', symbol: '▭', title: 'Rectangle', speakText: 'Rectangle. Two long sides and two short sides.', hint: 'Trace a long top, short side, long bottom, short side.', wordPrimary: 'Book', wordSecondary: 'Door', shapeId: 'rectangle'),
    LessonItem(key: 'shape_star', module: 'shapes', symbol: '☆', title: 'Star', speakText: 'Star. Shiny points in the night sky.', hint: 'Follow the points carefully one by one.', wordPrimary: 'Night Star', wordSecondary: 'Badge', shapeId: 'star'),
    LessonItem(key: 'shape_diamond', module: 'shapes', symbol: '◇', title: 'Diamond', speakText: 'Diamond. A kite-like shape with four slanted sides.', hint: 'Start at the top and connect all four corners.', wordPrimary: 'Kite', wordSecondary: 'Gem', shapeId: 'diamond'),
  ];

  static const List<LessonItem> lines = <LessonItem>[
    LessonItem(key: 'line_standing', module: 'lines', symbol: '|', title: 'Standing Line', speakText: 'Standing line. Straight from top to bottom.', hint: 'Start at the top blue dot and glide down.', wordPrimary: 'Vertical', shapeId: 'standing'),
    LessonItem(key: 'line_sleeping', module: 'lines', symbol: '—', title: 'Sleeping Line', speakText: 'Sleeping line. Flat from left to right.', hint: 'Slide smoothly from left to right.', wordPrimary: 'Horizontal', shapeId: 'sleeping'),
    LessonItem(key: 'line_slant_right', module: 'lines', symbol: '/', title: 'Upward Slant', speakText: 'Upward slant line. Climbing up like a hill.', hint: 'Start bottom left and climb up right.', wordPrimary: 'Diagonal', shapeId: 'slant_right'),
    LessonItem(key: 'line_slant_left', module: 'lines', symbol: '\\', title: 'Downward Slant', speakText: 'Downward slant line. Sliding down like a slide.', hint: 'Start top left and slide down right.', wordPrimary: 'Diagonal', shapeId: 'slant_left'),
    LessonItem(key: 'line_wave', module: 'lines', symbol: '∼', title: 'Curved Wave', speakText: 'Curved wave line. Smooth like calm water.', hint: 'Go up gently, then dip down gently.', wordPrimary: 'Wave', shapeId: 'wave'),
    LessonItem(key: 'line_zigzag', module: 'lines', symbol: '⋀', title: 'Zig-Zag Line', speakText: 'Zig-zag line. Up and down mountain peaks.', hint: 'Sharp gentle peaks across the screen.', wordPrimary: 'Mountains', shapeId: 'zigzag'),
  ];

  static const List<PoemItem> poems = <PoemItem>[
    PoemItem(
      key: 'poem_johny',
      title: 'Johny Johny Yes Papa',
      summary: 'A cheerful classic rhyme (Report Fig 3.9)',
      iconName: 'child',
      lines: <String>[
        'Johny, Johny,',
        'Yes, Papa?',
        'Eating sugar?',
        'No, Papa!',
        'Telling lies?',
        'No, Papa!',
        'Open your mouth,',
        'Ha! Ha! Ha!',
      ],
    ),
    PoemItem(
      key: 'poem_humpty',
      title: 'Humpty Dumpty',
      summary: 'A rhythmic classic nursery rhyme (Report Fig 3.9)',
      iconName: 'egg',
      lines: <String>[
        'Humpty Dumpty sat on a wall,',
        'Humpty Dumpty had a great fall.',
        'All the king’s horses and all the king’s men',
        'Couldn’t put Humpty together again.',
      ],
    ),
    PoemItem(
      key: 'poem_twinkle',
      title: 'Twinkle Twinkle Little Star',
      summary: 'Gentle bedtime rhythm for calming focus',
      iconName: 'star',
      lines: <String>[
        'Twinkle, twinkle, little star,',
        'How I wonder what you are!',
        'Up above the world so high,',
        'Like a diamond in the sky.',
      ],
    ),
    PoemItem(
      key: 'poem_rain',
      title: 'Rain Rain Go Away',
      summary: 'Simple repetitive melody aiding memory',
      iconName: 'cloud',
      lines: <String>[
        'Rain, rain, go away,',
        'Come again another day.',
        'Little friends want to play,',
        'Rain, rain, go away.',
      ],
    ),
    PoemItem(
      key: 'poem_baa',
      title: 'Baa Baa Black Sheep',
      summary: 'Counting & gentle rhythm practice',
      iconName: 'music',
      lines: <String>[
        'Baa, baa, black sheep,',
        'Have you any wool?',
        'Yes sir, yes sir,',
        'Three bags full.',
        'One for the master,',
        'One for the dame,',
        'And one for the little boy',
        'Who lives down the lane.',
      ],
    ),
  ];

  static const List<ColorLessonItem> colors = <ColorLessonItem>[
    ColorLessonItem(key: 'color_red', name: 'Red', colorHex: '#D96B6B', example: 'Apple'),
    ColorLessonItem(key: 'color_blue', name: 'Blue', colorHex: '#5B9BD5', example: 'Sky'),
    ColorLessonItem(key: 'color_green', name: 'Green', colorHex: '#63B387', example: 'Leaf'),
    ColorLessonItem(key: 'color_yellow', name: 'Yellow', colorHex: '#E9C46A', example: 'Sun'),
    ColorLessonItem(key: 'color_orange', name: 'Orange', colorHex: '#E99A5D', example: 'Orange'),
    ColorLessonItem(key: 'color_purple', name: 'Purple', colorHex: '#9A86C8', example: 'Grapes'),
  ];

  static const List<BadgeDefinition> badges = <BadgeDefinition>[
    BadgeDefinition(
      id: 'first_trace',
      title: 'First Step',
      description: 'Completed your very first activity with Pippo!',
      iconName: 'rocket',
      colorHex: '#4A90D9',
    ),
    BadgeDefinition(
      id: 'five_traces',
      title: 'Steady Hand',
      description: 'Completed 5 tracing activities (Report milestone).',
      iconName: 'brush',
      colorHex: '#3DA58A',
    ),
    BadgeDefinition(
      id: 'three_day_streak',
      title: '3-Day Streak',
      description: 'Practiced calmly for 3 days in a row!',
      iconName: 'flame',
      colorHex: '#E07A5F',
    ),
    BadgeDefinition(
      id: 'star_collector',
      title: 'Star Collector',
      description: 'Earned 25 shining stars across lessons.',
      iconName: 'star',
      colorHex: '#F6AD3C',
    ),
    BadgeDefinition(
      id: 'alphabet_explorer',
      title: 'Alphabet Explorer',
      description: 'Tried 5 or more Alphabet letters.',
      iconName: 'abc',
      colorHex: '#C26D2D',
    ),
    BadgeDefinition(
      id: 'number_buddy',
      title: 'Number Buddy',
      description: 'Completed 5 or more Number lessons.',
      iconName: 'numbers',
      colorHex: '#6B46C1',
    ),
    BadgeDefinition(
      id: 'shape_master',
      title: 'Shape Finder',
      description: 'Completed 3 or more Shapes & Geometry lessons.',
      iconName: 'shapes',
      colorHex: '#2B6CB0',
    ),
    BadgeDefinition(
      id: 'calm_breather',
      title: 'Calm Breather',
      description: 'Took a mindful pause in the Calm Corner.',
      iconName: 'spa',
      colorHex: '#2C7A7B',
    ),
  ];

  static List<LessonItem> allTraceable() => <LessonItem>[
        ...alphabets,
        ...numbers,
        ...shapes,
        ...lines,
      ];

  static LessonItem? findByKey(String key) {
    for (final item in allTraceable()) {
      if (item.key == key) return item;
    }
    return null;
  }

  static List<LessonItem> byModule(String module) {
    switch (module) {
      case 'alphabets':
        return alphabets;
      case 'numbers':
        return numbers;
      case 'shapes':
        return shapes;
      case 'lines':
        return lines;
      default:
        return alphabets;
    }
  }
}
