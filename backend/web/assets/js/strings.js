/** @typedef {'uk' | 'pl' | 'en'} Language */

const LANGUAGES = ['uk', 'pl', 'en'];

/**
 * @param {readonly string[]} languages
 * @returns {Language}
 */
export function pickLanguage(languages) {
  const primary = languages
    .map((language) => language.split('-')[0].toLowerCase())
    .find((language) => LANGUAGES.includes(language));

  return /** @type {Language} */ (primary ?? 'en');
}

export const LANGUAGE_NAMES = {
  uk: 'Українська',
  pl: 'Polski',
  en: 'English',
};

export const STRINGS = {
  uk: {
    language: 'Мова',
    change: 'Змінити',
    yourBooking: 'Ваш запис',
    summaryService: 'Послуга',
    summaryWhen: 'Коли',
    summaryTotal: 'Разом',
    notChosen: 'Не обрано',
    book: 'Записатися',
    missingService: 'Оберіть послугу, день і час.',
    missingTime: 'Оберіть день і час.',
    noSignUp: 'Без реєстрації',
    map: 'Карта',
    service: 'Послуга',
    dayAndTime: 'День і час',
    pickService: 'Оберіть послугу, щоб побачити вільний час.',
    pickDay: 'Оберіть день із крапкою, щоб побачити вільний час.',
    freeTime: 'Вільний час,',
    morning: 'Ранок',
    day: 'День',
    evening: 'Вечір',
    prevMonth: 'Попередній місяць',
    nextMonth: 'Наступний місяць',
    noWindows: 'Зараз немає вільного часу. Напишіть майстру.',
    closed: 'Онлайн-запис зараз закрито',
    closedHint: 'Напишіть майстру, щоб записатися.',
    notFound: 'Сторінку не знайдено',
    notFoundHint: 'Перевірте посилання.',
    loadFailed: 'Не вдалося завантажити сторінку',
    loadFailedHint: 'Перевірте інтернет і спробуйте ще раз.',
    retry: 'Спробувати ще раз',
  },
  pl: {
    language: 'Język',
    change: 'Zmień',
    yourBooking: 'Twoja wizyta',
    summaryService: 'Usługa',
    summaryWhen: 'Kiedy',
    summaryTotal: 'Razem',
    notChosen: 'Nie wybrano',
    book: 'Umów',
    missingService: 'Wybierz usługę, dzień i godzinę.',
    missingTime: 'Wybierz dzień i godzinę.',
    noSignUp: 'Bez rejestracji',
    map: 'Mapa',
    service: 'Usługa',
    dayAndTime: 'Dzień i godzina',
    pickService: 'Wybierz usługę, aby zobaczyć wolne terminy.',
    pickDay: 'Wybierz dzień z kropką, aby zobaczyć wolne godziny.',
    freeTime: 'Wolne godziny,',
    morning: 'Rano',
    day: 'Dzień',
    evening: 'Wieczór',
    prevMonth: 'Poprzedni miesiąc',
    nextMonth: 'Następny miesiąc',
    noWindows: 'Teraz nie ma wolnych terminów. Napisz do mistrza.',
    closed: 'Rezerwacja online jest teraz zamknięta',
    closedHint: 'Napisz do mistrza, aby się umówić.',
    notFound: 'Nie znaleziono strony',
    notFoundHint: 'Sprawdź link.',
    loadFailed: 'Nie udało się załadować strony',
    loadFailedHint: 'Sprawdź internet i spróbuj ponownie.',
    retry: 'Spróbuj ponownie',
  },
  en: {
    language: 'Language',
    change: 'Change',
    yourBooking: 'Your booking',
    summaryService: 'Service',
    summaryWhen: 'When',
    summaryTotal: 'Total',
    notChosen: 'Not chosen',
    book: 'Book',
    missingService: 'Pick a service, a day and a time.',
    missingTime: 'Pick a day and a time.',
    noSignUp: 'No sign-up',
    map: 'Map',
    service: 'Service',
    dayAndTime: 'Day and time',
    pickService: 'Pick a service to see free times.',
    pickDay: 'Pick a day with a dot to see free times.',
    freeTime: 'Free times,',
    morning: 'Morning',
    day: 'Afternoon',
    evening: 'Evening',
    prevMonth: 'Previous month',
    nextMonth: 'Next month',
    noWindows: 'No free times right now. Message the master.',
    closed: 'Online booking is closed for now',
    closedHint: 'Message the master to book.',
    notFound: 'Page not found',
    notFoundHint: 'Check the link.',
    loadFailed: 'Could not load the page',
    loadFailedHint: 'Check your connection and try again.',
    retry: 'Try again',
  },
};
