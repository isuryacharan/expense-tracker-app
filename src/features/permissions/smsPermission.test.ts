import { combineResults } from './smsPermission';

describe('combineResults', () => {
  test('is granted only when every permission is granted', () => {
    expect(combineResults(['granted', 'granted'])).toBe('granted');
    expect(combineResults(['granted', 'denied'])).toBe('denied');
    expect(combineResults(['granted', undefined])).toBe('denied');
  });

  test('is blocked when Android will not ask again', () => {
    expect(combineResults(['never_ask_again', 'never_ask_again'])).toBe('blocked');
    expect(combineResults(['denied', 'never_ask_again'])).toBe('blocked');
  });
});
