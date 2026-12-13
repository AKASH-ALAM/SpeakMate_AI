import 'package:speakmate_ai/features/learning_path/domain/course_path_models.dart';
import 'package:speakmate_ai/features/learning_path/domain/learning_path_repository.dart';
import 'package:speakmate_ai/features/onboarding/domain/learner_preferences.dart';

class _LessonSeed {
  const _LessonSeed({
    required this.dayNumber,
    required this.titleEn,
    required this.subtitleBn,
    required this.objectiveEn,
    required this.objectiveBn,
    required this.grammarOrFocus,
    required this.pronunciationTarget,
  });

  final int dayNumber;
  final String titleEn;
  final String subtitleBn;
  final String objectiveEn;
  final String objectiveBn;
  final String grammarOrFocus;
  final String pronunciationTarget;
}

class _WeekSeed {
  const _WeekSeed({
    required this.weekNumber,
    required this.titleEn,
    required this.subtitleBn,
    required this.themeSummaryEn,
    required this.examTitleEn,
    required this.examSubtitleBn,
    required this.examObjectiveEn,
    required this.examObjectiveBn,
    required this.lessons,
  });

  final int weekNumber;
  final String titleEn;
  final String subtitleBn;
  final String themeSummaryEn;
  final String examTitleEn;
  final String examSubtitleBn;
  final String examObjectiveEn;
  final String examObjectiveBn;
  final List<_LessonSeed> lessons;
}

class MockLearningPathRepository implements LearningPathRepository {
  const MockLearningPathRepository({
    this.completedNodeCount = 2,
    this.simulateError = false,
  });

  final int completedNodeCount;
  final bool simulateError;

  static const int _weeklyExamMinutes = 30;
  static const int _monthlyExamMinutes = 45;

  static const List<_WeekSeed> _weekSeeds = [
    _WeekSeed(
      weekNumber: 1,
      titleEn: 'Week 1: Greetings & Introductions',
      subtitleBn: 'সপ্তাহ ১: কুশল বিনিময় ও নিজের পরিচয়',
      themeSummaryEn:
          'Greet people naturally, introduce yourself, ask basic personal details, and stay polite in first conversations.',
      examTitleEn: 'Week 1 Weekly Exam',
      examSubtitleBn: 'সপ্তাহ ১-এর সাপ্তাহিক পরীক্ষা',
      examObjectiveEn:
          'Assess all 8 skills across Week 1 greetings, introductions, numbers, and polite questions with fresh examples.',
      examObjectiveBn:
          'প্রথম ৭ দিনের সব দক্ষতার ওপর নতুন উদাহরণসহ ১০০ নম্বরের মূল্যায়ন।',
      lessons: [
        _LessonSeed(
          dayNumber: 1,
          titleEn: 'Hello and Goodbye',
          subtitleBn: 'দেখা হলে কুশল বিনিময় ও বিদায় জানানো',
          objectiveEn:
              'Greet people politely at different times of day and say goodbye naturally.',
          objectiveBn:
              'দিনের বিভিন্ন সময়ে ভদ্রভাবে সালাম বা কুশল বিনিময় এবং স্বাভাবিকভাবে বিদায় জানাতে পারবেন।',
          grammarOrFocus: 'Time-of-day greetings & polite farewells',
          pronunciationTarget:
              'Friendly rising-falling intonation on greetings',
        ),
        _LessonSeed(
          dayNumber: 2,
          titleEn: 'Introducing Yourself',
          subtitleBn: 'সহজ ইংরেজিতে নিজের নাম ও সংক্ষিপ্ত পরিচয় দেওয়া',
          objectiveEn:
              'Share your name, greeting, and a short line about yourself clearly.',
          objectiveBn:
              'পরিষ্কারভাবে নিজের নাম ও সংক্ষিপ্ত পরিচয় ইংরেজিতে বলতে পারবেন।',
          grammarOrFocus: "Verb 'be' (I am / I'm, My name is)",
          pronunciationTarget:
              "Smooth contraction in \"I'm\" and \"My name's\"",
        ),
        _LessonSeed(
          dayNumber: 3,
          titleEn: "Asking Someone's Name and Country",
          subtitleBn: 'অন্যের নাম ও দেশ সম্পর্কে ভদ্রভাবে জানতে চাওয়া',
          objectiveEn:
              'Ask where someone is from and answer questions about your own country.',
          objectiveBn:
              'কারও নাম ও দেশ ভদ্রভাবে জিজ্ঞেস করতে এবং নিজের দেশের কথা বলতে পারবেন।',
          grammarOrFocus:
              "Wh- questions with 'be' (What's / Where are you from?)",
          pronunciationTarget: 'Linking in "Where are you from?"',
        ),
        _LessonSeed(
          dayNumber: 4,
          titleEn: 'Saying Where You Live',
          subtitleBn: 'আপনি কোথায় থাকেন তা স্পষ্টভাবে বলা',
          objectiveEn:
              'Talk about your city or neighborhood and ask where others live.',
          objectiveBn:
              'নিজের শহর বা এলাকার কথা বলতে এবং অন্যদের ঠিকানা জানতে চাইতে পারবেন।',
          grammarOrFocus: 'Simple present: I live in / Do you live in...?',
          pronunciationTarget:
              'Short /ɪ/ vs. long /iː/ contrast (live vs. leave)',
        ),
        _LessonSeed(
          dayNumber: 5,
          titleEn: 'Numbers, Age and Contact Details',
          subtitleBn: 'সংখ্যা, বয়স ও ফোন নম্বর ইংরেজিতে বলা ও বোঝা',
          objectiveEn:
              'Understand and say numbers, ages, and phone numbers without hesitation.',
          objectiveBn:
              'সংখ্যা, বয়স ও ফোন নম্বর ইংরেজিতে শুনে বুঝতে ও স্পষ্টভাবে বলতে পারবেন।',
          grammarOrFocus: 'Numbers 0–100 & asking age/phone details',
          pronunciationTarget: 'Stress contrast in -teen vs. -ty (15 vs. 50)',
        ),
        _LessonSeed(
          dayNumber: 6,
          titleEn: 'Polite Questions and Responses',
          subtitleBn: 'ভদ্রভাবে প্রশ্ন করা এবং সৌজন্যমূলক উত্তর দেওয়া',
          objectiveEn:
              'Use please, thank you, excuse me, and simple polite requests in daily life.',
          objectiveBn:
              'দৈনন্দিন আলাপে please, thank you ও excuse me ব্যবহার করে ভদ্রভাবে কথা বলতে পারবেন।',
          grammarOrFocus: 'Polite phrases (Excuse me, Could you repeat...?)',
          pronunciationTarget: 'Clear /p/ and /t/ aspiration in polite phrases',
        ),
        _LessonSeed(
          dayNumber: 7,
          titleEn: 'Review and Real-Life Introduction Mission',
          subtitleBn: 'প্রথম সপ্তাহের পুনরালোচনা ও বাস্তব পরিচয়ের কথোপকথন',
          objectiveEn:
              'Combine Week 1 expressions in a realistic first-meeting conversation.',
          objectiveBn:
              'প্রথম সপ্তাহের শেখা বাক্যগুলো মিলিয়ে বাস্তব প্রথম পরিচয়ের কথোপকথন চালাতে পারবেন।',
          grammarOrFocus: 'Week 1 integrated review & retrieval',
          pronunciationTarget:
              'Natural pacing and sentence stress in introductions',
        ),
      ],
    ),
    _WeekSeed(
      weekNumber: 2,
      titleEn: 'Week 2: Family & Friends',
      subtitleBn: 'সপ্তাহ ২: পরিবার ও বন্ধুদের কথা',
      themeSummaryEn:
          'Introduce family members, describe people simply, and use possessives and have/has accurately.',
      examTitleEn: 'Week 2 Weekly Exam',
      examSubtitleBn: 'সপ্তাহ ২-এর সাপ্তাহিক পরীক্ষা',
      examObjectiveEn:
          'Assess all 8 skills across Week 2 family vocabulary, descriptions, possessives, and have/has structures.',
      examObjectiveBn:
          'পরিবার ও পরিচিতদের বিষয়ে শেখা দক্ষতার ওপর ১০০ নম্বরের মূল্যায়ন।',
      lessons: [
        _LessonSeed(
          dayNumber: 8,
          titleEn: 'Family Members',
          subtitleBn: 'পরিবারের সদস্যদের পরিচয় ও সম্পর্ক নিয়ে কথা বলা',
          objectiveEn:
              'Name close family members and introduce them in simple sentences.',
          objectiveBn:
              'পরিবারের সদস্যদের পরিচয় সহজ ও স্পষ্ট ইংরেজি বাক্যে তুলে ধরতে পারবেন।',
          grammarOrFocus: 'This is my... / These are my...',
          pronunciationTarget:
              'Voiced /ð/ in "this", "these", "mother", "brother"',
        ),
        _LessonSeed(
          dayNumber: 9,
          titleEn: 'Describing People',
          subtitleBn: 'মানুষের চেহারা ও স্বভাব সহজ বাক্যে বর্ণনা করা',
          objectiveEn:
              'Describe basic appearance and personality traits politely.',
          objectiveBn:
              'কারও সাধারণ চেহারা ও স্বভাব সহজ ও ভদ্র ইংরেজিতে বর্ণনা করতে পারবেন।',
          grammarOrFocus: 'Be + common adjectives (kind, tall, friendly)',
          pronunciationTarget: 'Word stress in two-syllable adjectives',
        ),
        _LessonSeed(
          dayNumber: 10,
          titleEn: 'Talking About Friends',
          subtitleBn: 'বন্ধুদের সম্পর্কে ছোট ও স্বাভাবিক বাক্যে বলা',
          objectiveEn:
              'Share simple details about a close friend and what you enjoy together.',
          objectiveBn:
              'বন্ধুর সম্পর্কে সংক্ষিপ্ত ও স্বাভাবিক ইংরেজিতে কথা বলতে পারবেন।',
          grammarOrFocus: 'Subject pronouns (he, she, they) + verb agreement',
          pronunciationTarget: 'Clear /f/ and /v/ contrast (friend vs. very)',
        ),
        _LessonSeed(
          dayNumber: 11,
          titleEn: 'Possessives: my, your, his, her',
          subtitleBn:
              'কার কোন জিনিস বা সম্পর্ক তা বোঝাতে my, your, his, her-এর ব্যবহার',
          objectiveEn:
              'Choose my, your, his, and her accurately when talking about people and belongings.',
          objectiveBn:
              'ব্যক্তি ও জিনিসের মালিকানা বোঝাতে my, your, his, her সঠিকভাবে ব্যবহার করতে পারবেন।',
          grammarOrFocus:
              'Possessive adjectives (my, your, his, her, our, their)',
          pronunciationTarget:
              'Weak unstressed forms of "his" and "her" in flow',
        ),
        _LessonSeed(
          dayNumber: 12,
          titleEn: 'Have/Has in Simple Sentences',
          subtitleBn: 'আছে বা থাকা বোঝাতে have ও has দিয়ে সহজ বাক্য তৈরি',
          objectiveEn:
              'State family size and personal belongings using have and has.',
          objectiveBn:
              'পরিবারের সদস্যসংখ্যা ও নিজের জিনিসপত্র নিয়ে have ও has দিয়ে বাক্য বলতে পারবেন।',
          grammarOrFocus: 'I/You/We/They have vs. He/She has',
          pronunciationTarget: 'Final /z/ sound in "has" vs. /v/ in "have"',
        ),
        _LessonSeed(
          dayNumber: 13,
          titleEn: 'Asking About Family',
          subtitleBn: 'কারও পরিবার সম্পর্কে ভদ্রভাবে প্রশ্ন করা ও উত্তর দেওয়া',
          objectiveEn:
              'Ask polite questions about someone’s family and respond naturally.',
          objectiveBn:
              'অন্যের পরিবার সম্পর্কে ভদ্রভাবে প্রশ্ন করতে এবং স্বাভাবিক উত্তর দিতে পারবেন।',
          grammarOrFocus: 'Do you have...? / How many... do you have?',
          pronunciationTarget: 'Rising intonation on yes/no questions',
        ),
        _LessonSeed(
          dayNumber: 14,
          titleEn: 'Review and Family-Description Mission',
          subtitleBn:
              'দ্বিতীয় সপ্তাহের পুনরালোচনা ও পরিবার নিয়ে কথা বলার অনুশীলন',
          objectiveEn:
              'Speak independently for 45–60 seconds describing your family and a friend.',
          objectiveBn:
              'দ্বিতীয় সপ্তাহের সব বিষয় মিলিয়ে নিজের পরিবার ও বন্ধু সম্পর্কে গুছিয়ে বলতে পারবেন।',
          grammarOrFocus: 'Week 2 integrated review & retrieval',
          pronunciationTarget: 'Connected speech with possessives and linking',
        ),
      ],
    ),
    _WeekSeed(
      weekNumber: 3,
      titleEn: 'Week 3: Daily Routines & Time',
      subtitleBn: 'সপ্তাহ ৩: প্রতিদিনের রুটিন ও সময়',
      themeSummaryEn:
          'Describe daily schedules, tell the time clearly, and use Present Simple with frequency adverbs.',
      examTitleEn: 'Week 3 Weekly Exam',
      examSubtitleBn: 'সপ্তাহ ৩-এর সাপ্তাহিক পরীক্ষা',
      examObjectiveEn:
          'Assess all 8 skills across Week 3 daily routines, time expressions, Present Simple, and frequency adverbs.',
      examObjectiveBn:
          'রুটিন, সময় ও Present Simple-এর ওপর ১০০ নম্বরের মূল্যায়ন।',
      lessons: [
        _LessonSeed(
          dayNumber: 15,
          titleEn: 'Daily Activities',
          subtitleBn: 'সকাল থেকে রাতের দৈনন্দিন কাজের ইংরেজি প্রকাশ',
          objectiveEn:
              'Name everyday morning, afternoon, and evening activities clearly.',
          objectiveBn:
              'সকাল থেকে রাত পর্যন্ত প্রতিদিনের সাধারণ কাজগুলো ইংরেজিতে বলতে পারবেন।',
          grammarOrFocus: 'Core routine verb phrases (wake up, go to work)',
          pronunciationTarget: 'Linking verb + preposition (wake_up, get_up)',
        ),
        _LessonSeed(
          dayNumber: 16,
          titleEn: 'Telling the Time',
          subtitleBn: 'ঘড়ি দেখে সময় বলা ও সময় জানতে চাওয়া',
          objectiveEn:
              'Ask for the time and understand common clock expressions in spoken English.',
          objectiveBn:
              'ঘড়ির সময় জানতে চাইতে এবং শুনে সঠিকভাবে সময় বুঝতে ও বলতে পারবেন।',
          grammarOrFocus: "What time is it? / It's... / at + time",
          pronunciationTarget: 'Clear /t/ and /θ/ contrast (two vs. thirty)',
        ),
        _LessonSeed(
          dayNumber: 17,
          titleEn: 'Days and Daily Schedules',
          subtitleBn: 'সপ্তাহের দিন ও প্রতিদিনের কাজের সময়সূচি বলা',
          objectiveEn:
              'Connect days of the week with time prepositions to explain your schedule.',
          objectiveBn:
              'সপ্তাহের দিন ও সময় মিলিয়ে নিজের কাজের সময়সূচি গুছিয়ে বলতে পারবেন।',
          grammarOrFocus:
              'Prepositions of time: on Monday, in the morning, at 8',
          pronunciationTarget: 'Pronunciation of Wednesday & Thursday',
        ),
        _LessonSeed(
          dayNumber: 18,
          titleEn: 'Present Simple: Affirmative',
          subtitleBn:
              'নিয়মিত অভ্যাসের কথা বলতে Present Simple-এর ইতিবাচক বাক্য',
          objectiveEn:
              'Describe your own habits and another person’s daily routine with -s/-es endings.',
          objectiveBn:
              'নিজের ও অন্যের নিয়মিত অভ্যাসের কথা সঠিকভাবে Present Simple-এ বলতে পারবেন।',
          grammarOrFocus: 'Present Simple affirmative + 3rd person -s/-es',
          pronunciationTarget: 'Third-person /s/, /z/, and /ɪz/ endings',
        ),
        _LessonSeed(
          dayNumber: 19,
          titleEn: 'Present Simple: Questions and Negatives',
          subtitleBn: 'দৈনন্দিন অভ্যাস নিয়ে প্রশ্ন করা ও না-বোধক উত্তর দেওয়া',
          objectiveEn:
              'Ask about routines and say what you do not do using do/does naturally.',
          objectiveBn:
              'অন্যের রুটিন নিয়ে প্রশ্ন করতে এবং don’t/doesn’t দিয়ে না-বোধক উত্তর দিতে পারবেন।',
          grammarOrFocus: "Do/Does questions & don't/doesn't negatives",
          pronunciationTarget: 'Reduced "Do you" (/dʒuː/ or /də jə/) listening',
        ),
        _LessonSeed(
          dayNumber: 20,
          titleEn: 'Frequency Adverbs',
          subtitleBn:
              'কত ঘনঘন কাজ করেন তা বোঝাতে always, usually, sometimes-এর ব্যবহার',
          objectiveEn:
              'Place always, usually, often, sometimes, and never naturally in sentences.',
          objectiveBn:
              'কোনো কাজ কতটা নিয়মিত করেন তা always, usually, sometimes দিয়ে বলতে পারবেন।',
          grammarOrFocus: 'Adverb placement before main verbs and after "be"',
          pronunciationTarget: 'Word stress in "usually" and "sometimes"',
        ),
        _LessonSeed(
          dayNumber: 21,
          titleEn: 'Review and Daily-Routine Speaking Mission',
          subtitleBn: 'তৃতীয় সপ্তাহের পুনরালোচনা ও নিজের সারাদিনের রুটিন বলা',
          objectiveEn:
              'Narrate a typical weekday and weekend without reading from a script.',
          objectiveBn:
              'তৃতীয় সপ্তাহের শেখা কাঠামো ব্যবহার করে নিজের সাধারণ দিনের রুটিন বলতে পারবেন।',
          grammarOrFocus: 'Week 3 integrated review & retrieval',
          pronunciationTarget:
              'Sentence rhythm and pausing between routine steps',
        ),
      ],
    ),
    _WeekSeed(
      weekNumber: 4,
      titleEn: 'Week 4: Food & Ordering at a Café',
      subtitleBn: 'সপ্তাহ ৪: খাবার ও ক্যাফেতে অর্ডার করা',
      themeSummaryEn:
          'Talk about food preferences, ask about menu items and prices, and order politely in a café or restaurant.',
      examTitleEn: 'Week 4 Weekly Exam',
      examSubtitleBn: 'সপ্তাহ ৪-এর সাপ্তাহিক পরীক্ষা',
      examObjectiveEn:
          'Assess all 8 skills across Week 4 food vocabulary, likes/dislikes, prices, and polite café ordering.',
      examObjectiveBn:
          'খাবার ও রেস্তোরাঁর ইংরেজি দক্ষতার ওপর ১০০ নম্বরের মূল্যায়ন।',
      lessons: [
        _LessonSeed(
          dayNumber: 22,
          titleEn: 'Food and Drink Vocabulary',
          subtitleBn: 'পরিচিত খাবার ও পানীয়ের নাম এবং উচ্চারণ',
          objectiveEn:
              'Recognize and pronounce common everyday meals, snacks, and drinks.',
          objectiveBn:
              'পরিচিত খাবার ও পানীয়ের ইংরেজি নাম শুনে বুঝতে ও স্পষ্টভাবে উচ্চারণ করতে পারবেন।',
          grammarOrFocus: 'Everyday food & drink nouns with a/an/some',
          pronunciationTarget: 'Clear vowel contrast in "cup" vs. "coffee"',
        ),
        _LessonSeed(
          dayNumber: 23,
          titleEn: 'Likes and Dislikes',
          subtitleBn: 'পছন্দ ও অপছন্দের খাবার নিয়ে স্বাভাবিক বাক্যে বলা',
          objectiveEn:
              'Express what food you like, prefer, or dislike politely in conversation.',
          objectiveBn:
              'কোন খাবার পছন্দ বা অপছন্দ করেন তা ভদ্র ও স্বাভাবিক ইংরেজিতে বলতে পারবেন।',
          grammarOrFocus: "I like / I don't like / Do you like...?",
          pronunciationTarget: 'Contrastive stress when comparing food choices',
        ),
        _LessonSeed(
          dayNumber: 24,
          titleEn: 'Countable and Uncountable Nouns (Introductory)',
          subtitleBn: 'গোনা যায় ও গোনা যায় না এমন খাবারের নামের সহজ নিয়ম',
          objectiveEn:
              'Use a/an, some, and simple containers (a cup of, a bottle of) accurately.',
          objectiveBn:
              'খাবারের ক্ষেত্রে a/an, some এবং a cup of-এর মতো প্রকাশ সঠিকভাবে ব্যবহার করতে পারবেন।',
          grammarOrFocus: 'Countable vs. uncountable food nouns + quantifiers',
          pronunciationTarget: 'Weak form of "of" in "a cup of tea"',
        ),
        _LessonSeed(
          dayNumber: 25,
          titleEn: 'Ordering Politely',
          subtitleBn: 'ক্যাফে বা রেস্তোরাঁয় ভদ্রভাবে খাবার অর্ডার করা',
          objectiveEn:
              'Order drinks and meals politely using "I would like" and "Can I have...?"',
          objectiveBn:
              'ক্যাফে বা রেস্তোরাঁয় ভদ্র ও স্বাভাবিক ইংরেজিতে খাবার অর্ডার করতে পারবেন।',
          grammarOrFocus:
              "Polite requests: I'd like... / Can I have... please?",
          pronunciationTarget:
              "Smooth contraction in \"I'd like\" (/aɪd laɪk/)",
        ),
        _LessonSeed(
          dayNumber: 26,
          titleEn: 'Asking About Price and Menu Items',
          subtitleBn: 'মেনুর খাবার ও দাম সম্পর্কে জিজ্ঞেস করা এবং শুনে বোঝা',
          objectiveEn:
              'Ask how much items cost, check ingredients, and catch prices in spoken replies.',
          objectiveBn:
              'মেনুর খাবার ও দাম জিজ্ঞেস করতে এবং উত্তর শুনে সঠিক দাম বুঝতে পারবেন।',
          grammarOrFocus: 'How much is / are...? & clarifying menu details',
          pronunciationTarget:
              'Catching numbers and currency amounts at natural pace',
        ),
        _LessonSeed(
          dayNumber: 27,
          titleEn: 'Restaurant Dialogue and Listening',
          subtitleBn: 'রেস্তোরাঁর বাস্তব কথোপকথন শুনে মূল কথা ও তথ্য বোঝা',
          objectiveEn:
              'Follow a full café conversation for gist, order details, and polite follow-ups.',
          objectiveBn:
              'রেস্তোরাঁর পূর্ণাঙ্গ কথোপকথন শুনে মূল বক্তব্য ও বিস্তারিত তথ্য বুঝতে পারবেন।',
          grammarOrFocus:
              'Listening for gist, sequence, and polite follow-up questions',
          pronunciationTarget:
              'Connected speech in "Anything else?" and "Here you go"',
        ),
        _LessonSeed(
          dayNumber: 28,
          titleEn: 'Review and Restaurant Roleplay Mission',
          subtitleBn:
              'চতুর্থ সপ্তাহের পুনরালোচনা ও রেস্তোরাঁয় কথোপকথনের রোলপ্লে',
          objectiveEn:
              'Complete a full café ordering roleplay from greeting to paying the bill.',
          objectiveBn:
              'চতুর্থ সপ্তাহের সব দক্ষতা কাজে লাগিয়ে শুরু থেকে শেষ পর্যন্ত ক্যাফে রোলপ্লে করতে পারবেন।',
          grammarOrFocus: 'Week 4 integrated review & real-life transfer',
          pronunciationTarget:
              'Clear, polite intonation across multi-turn dialogue',
        ),
      ],
    ),
  ];

  @override
  Future<CoursePathOverview> loadA1CoursePath({
    required LearnerPreferences preferences,
  }) async {
    if (simulateError) {
      throw Exception('Failed to load course path');
    }

    final lessonMinutes = preferences.dailyTarget.minutes;
    final clampedCompleted = completedNodeCount.clamp(0, 33);

    var sequenceIndex = 0;
    final builtWeeks = <LearningWeekUnit>[];
    final weeklyExamIds = <String>[];
    String? previousNodeId;
    String? previousNodeLabel;

    for (final weekSeed in _weekSeeds) {
      final weekNodes = <LearningPathNode>[];
      final weekLessonIds = <String>[];

      for (final lessonSeed in weekSeed.lessons) {
        final nodeId = 'a1_w${weekSeed.weekNumber}_d${lessonSeed.dayNumber}';
        final status = _statusForIndex(sequenceIndex, clampedCompleted);
        final prerequisites = previousNodeId == null
            ? const <String>[]
            : <String>[previousNodeId];
        final unlockRule = previousNodeLabel == null
            ? 'Available immediately as your first A1 lesson.'
            : 'Complete $previousNodeLabel to unlock.';

        weekNodes.add(
          LearningPathNode(
            id: nodeId,
            sequenceNumber: sequenceIndex + 1,
            weekNumber: weekSeed.weekNumber,
            lessonDayNumber: lessonSeed.dayNumber,
            type: PathNodeType.dailyLesson,
            status: status,
            titleEn: lessonSeed.titleEn,
            subtitleBn: lessonSeed.subtitleBn,
            objectiveEn: lessonSeed.objectiveEn,
            objectiveBn: lessonSeed.objectiveBn,
            grammarOrFocus: lessonSeed.grammarOrFocus,
            pronunciationTarget: lessonSeed.pronunciationTarget,
            estimatedMinutes: lessonMinutes,
            prerequisiteIds: prerequisites,
            unlockRuleEn: unlockRule,
          ),
        );

        weekLessonIds.add(nodeId);
        previousNodeId = nodeId;
        previousNodeLabel =
            'Day ${lessonSeed.dayNumber}: ${lessonSeed.titleEn}';
        sequenceIndex++;
      }

      final examId = 'a1_w${weekSeed.weekNumber}_exam';
      final examStatus = _statusForIndex(sequenceIndex, clampedCompleted);

      weekNodes.add(
        LearningPathNode(
          id: examId,
          sequenceNumber: sequenceIndex + 1,
          weekNumber: weekSeed.weekNumber,
          lessonDayNumber: null,
          type: PathNodeType.weeklyExam,
          status: examStatus,
          titleEn: weekSeed.examTitleEn,
          subtitleBn: weekSeed.examSubtitleBn,
          objectiveEn: weekSeed.examObjectiveEn,
          objectiveBn: weekSeed.examObjectiveBn,
          grammarOrFocus:
              '100-mark 8-skill assessment covering Week ${weekSeed.weekNumber}',
          pronunciationTarget:
              'Guided speaking, target sounds, shadowing & intelligibility check',
          estimatedMinutes: _weeklyExamMinutes,
          prerequisiteIds: List<String>.unmodifiable(weekLessonIds),
          unlockRuleEn:
              'Complete all 7 lesson days in Week ${weekSeed.weekNumber} to unlock.',
        ),
      );

      weeklyExamIds.add(examId);
      previousNodeId = examId;
      previousNodeLabel = weekSeed.examTitleEn;
      sequenceIndex++;

      builtWeeks.add(
        LearningWeekUnit(
          weekNumber: weekSeed.weekNumber,
          titleEn: weekSeed.titleEn,
          subtitleBn: weekSeed.subtitleBn,
          themeSummaryEn: weekSeed.themeSummaryEn,
          nodes: List<LearningPathNode>.unmodifiable(weekNodes),
        ),
      );
    }

    final monthlyExamStatus = _statusForIndex(sequenceIndex, clampedCompleted);
    final monthlyExam = LearningPathNode(
      id: 'a1_monthly_exam',
      sequenceNumber: sequenceIndex + 1,
      weekNumber: 4,
      lessonDayNumber: null,
      type: PathNodeType.monthlyExam,
      status: monthlyExamStatus,
      titleEn: 'A1 Monthly Comprehensive Exam',
      subtitleBn: 'মাসিক সমন্বিত মূল্যায়ন পরীক্ষা (সপ্তাহ ১–৪)',
      objectiveEn:
          'Cumulative 8-skill assessment covering all 4 weekly blocks with fresh transfer tasks and a skill-wise revision plan.',
      objectiveBn:
          'চার সপ্তাহের সম্পূর্ণ পাঠ্যক্রম ও নতুন উদাহরণের ওপর ১০০ নম্বরের পূর্ণাঙ্গ পরীক্ষা এবং দক্ষতাভিত্তিক রিপোর্ট।',
      grammarOrFocus:
          'Cumulative blueprint across Weeks 1–4 (familiar + transfer tasks)',
      pronunciationTarget:
          'Multi-segment oral responses, sound contrast & natural rhythm',
      estimatedMinutes: _monthlyExamMinutes,
      prerequisiteIds: List<String>.unmodifiable(weeklyExamIds),
      unlockRuleEn:
          'Complete all 4 learning weeks (28 lessons + 4 weekly exams) to unlock.',
    );

    return CoursePathOverview(
      courseId: 'a1_starter',
      levelBadge: 'A1 Starter • CEFR-Inspired',
      titleEn: 'A1 Everyday English Path',
      subtitleBn:
          'দৈনন্দিন জীবনে ইংরেজি শোনা ও কথা বলার ৪ সপ্তাহের গাইডেড কোর্স।',
      weeks: List<LearningWeekUnit>.unmodifiable(builtWeeks),
      monthlyExam: monthlyExam,
    );
  }

  PathNodeStatus _statusForIndex(int index, int clampedCompleted) {
    if (index < clampedCompleted) {
      return PathNodeStatus.completed;
    }
    if (index == clampedCompleted) {
      return PathNodeStatus.current;
    }
    return PathNodeStatus.locked;
  }
}
