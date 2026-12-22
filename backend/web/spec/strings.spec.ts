import { pickLanguage, STRINGS } from '../assets/js/strings.js';

describe('pickLanguage', () => {
  it.each([
    [['ru-RU', 'uk-UA'], 'uk'],
    [['pl-PL', 'en'], 'pl'],
    [['en-GB'], 'en'],
    [['de'], 'en'],
    [[], 'en'],
  ])('picks %p as %p', (languages, language) => {
    expect(pickLanguage(languages)).toBe(language);
  });
});

describe('STRINGS', () => {
  it('has the same keys in every language', () => {
    const keys = Object.keys(STRINGS.uk).sort();

    expect(Object.keys(STRINGS.pl).sort()).toEqual(keys);
    expect(Object.keys(STRINGS.en).sort()).toEqual(keys);
  });

  it('has no long dash and no empty text', () => {
    const texts = Object.values(STRINGS).flatMap((strings) =>
      Object.values(strings).map((text) =>
        typeof text === 'function' ? text('Instagram') : text,
      ),
    );

    expect(texts.filter((text) => /[—–]/.test(text) || !text)).toEqual([]);
  });
});

describe('pickLanguage with a saved choice', () => {
  it('puts the saved language before the browser ones', () => {
    expect(pickLanguage(['pl', 'uk-UA'])).toBe('pl');
  });

  it('skips a saved value it does not know', () => {
    expect(pickLanguage(['xx', 'uk-UA'])).toBe('uk');
  });
});
