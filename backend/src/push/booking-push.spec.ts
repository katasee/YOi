import { Logger } from '@nestjs/common';
import { FakeDeviceStore } from '../../test/fake-device-store';
import { FakePushSender } from '../../test/fake-push-sender';
import { BookingEvent } from '../booking/booking-event';
import { Device } from '../devices/device';
import { BookingPush } from './booking-push';

const event: BookingEvent = {
  notificationId: 'n1',
  clientId: 'c1',
  clientName: 'Анна',
  serviceName: 'Манікюр',
  date: '2026-12-28',
  time: '14:00',
};
const first: Device = {
  token: 'a'.repeat(64),
  environment: 'production',
  language: 'uk',
};
const second: Device = {
  token: 'b'.repeat(64),
  environment: 'sandbox',
  language: 'pl',
};

describe('BookingPush', () => {
  let devices: FakeDeviceStore;
  let sender: FakePushSender;
  let push: BookingPush;
  let warn: jest.SpyInstance;

  beforeEach(async () => {
    warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation();
    jest.spyOn(Logger.prototype, 'log').mockImplementation();
    devices = new FakeDeviceStore();
    sender = new FakePushSender();
    push = new BookingPush(devices, sender);
    await devices.save('u1', first);
    await devices.save('u1', second);
  });

  afterEach(() => jest.restoreAllMocks());

  it("tells every phone of the master, and nobody else's", async () => {
    await devices.save('u2', { ...first, token: 'c'.repeat(64) });

    await push.notify('u1', event);

    expect(
      sender.sent.map(({ token, message }) => [token, message.title]),
    ).toEqual([
      [first.token, 'Новий запис: Анна'],
      [second.token, 'Nowa rezerwacja: Анна'],
    ]);
  });

  it('forgets a dead phone and still tells the other', async () => {
    sender.answers.set(first.token, () => Promise.resolve({ status: 'gone' }));

    await push.notify('u1', event);

    expect(sender.sent).toHaveLength(2);
    expect(await devices.list('u1')).toEqual([second]);
  });

  it('survives a failure, keeps the phone and logs no private data', async () => {
    sender.answers.set(first.token, () =>
      Promise.resolve({ status: 'failed', reason: 'timeout' }),
    );
    sender.answers.set(second.token, () =>
      Promise.reject(new TypeError(`Анна ${second.token}`)),
    );

    await push.notify('u1', event);

    expect(await devices.list('u1')).toEqual([first, second]);
    expect(warn.mock.calls.flat().sort()).toEqual([
      'Push failed: u1 TypeError',
      'Push failed: u1 timeout',
    ]);
  });

  it('survives an unreachable store', async () => {
    jest.spyOn(devices, 'list').mockRejectedValue(new Error('down'));

    await expect(push.notify('u1', event)).resolves.toBeUndefined();
    expect(warn).toHaveBeenCalledWith('Push failed: u1 Error');
  });

  it('does nothing without a key', async () => {
    const list = jest.spyOn(devices, 'list');

    await new BookingPush(devices, null).notify('u1', event);

    expect(list).not.toHaveBeenCalled();
  });
});
