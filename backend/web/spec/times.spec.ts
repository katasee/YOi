import { dayParts } from '../assets/js/times.js';

const window = (time: string) => ({ id: time, time });

describe('dayParts', () => {
  it('splits a day into morning, day and evening', () => {
    const parts = dayParts(['17:00', '12:00', '11:59', '16:59'].map(window));

    expect(parts).toEqual([
      { part: 'morning', windows: [window('11:59')] },
      { part: 'day', windows: [window('12:00'), window('16:59')] },
      { part: 'evening', windows: [window('17:00')] },
    ]);
  });

  it('leaves out an empty part', () => {
    const parts = dayParts([window('18:30')]);

    expect(parts).toEqual([{ part: 'evening', windows: [window('18:30')] }]);
  });
});
