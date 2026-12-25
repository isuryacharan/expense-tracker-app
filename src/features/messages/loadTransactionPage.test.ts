import type { GetMessagesOptions, SmsMessage } from '@modules/sms-reader';

import { appendPage, loadTransactionPage } from './loadTransactionPage';

function fakeSms(id: number, isTransaction: boolean): SmsMessage {
  return {
    id: String(id),
    sender: 'AD-DEMOBK-S',
    body: isTransaction ? `Rs ${id + 1} debited from A/c XX1234` : 'Welcome to Demo Bank',
    timestampMs: 1_000_000 - id,
  };
}

function fakeInbox(messages: SmsMessage[]) {
  return jest.fn(async ({ limit, offset }: GetMessagesOptions) =>
    messages.slice(offset, offset + limit),
  );
}

describe('loadTransactionPage', () => {
  test('returns nothing for an empty inbox', async () => {
    const page = await loadTransactionPage(fakeInbox([]), 0);
    expect(page).toEqual({ messages: [], nextOffset: null });
  });

  test('keeps only transactions, in the same order', async () => {
    const inbox = [fakeSms(0, true), fakeSms(1, false), fakeSms(2, true)];
    const page = await loadTransactionPage(fakeInbox(inbox), 0);
    expect(page.messages.map((sms) => sms.id)).toEqual(['0', '2']);
    expect(page.nextOffset).toBeNull();
  });

  test('keeps reading when transactions are rare, then continues from the right place', async () => {
    const inbox = Array.from({ length: 1000 }, (_, id) => fakeSms(id, id % 20 === 0));
    const getMessages = fakeInbox(inbox);

    const first = await loadTransactionPage(getMessages, 0);
    expect(getMessages).toHaveBeenCalledTimes(2);
    expect(first.messages).toHaveLength(30);
    expect(first.nextOffset).toBe(600);

    const second = await loadTransactionPage(getMessages, 600);
    expect(second.messages).toHaveLength(20);
    expect(second.nextOffset).toBeNull();
  });

  test('passes read errors on', async () => {
    const getMessages = jest.fn().mockRejectedValue(new Error('no permission'));
    await expect(loadTransactionPage(getMessages, 0)).rejects.toThrow('no permission');
  });
});

test('appendPage skips messages that are already listed', () => {
  const [a, b, c] = [fakeSms(0, true), fakeSms(1, true), fakeSms(2, true)];
  expect(appendPage([a, b], [b, c]).map((sms) => sms.id)).toEqual(['0', '1', '2']);
});
