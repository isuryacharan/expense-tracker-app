import type { GetMessagesOptions, SmsMessage } from '@modules/sms-reader';

import { isLikelyTransactionSms } from '@/parsing/isLikelyTransactionSms';

export type TransactionPage = {
  messages: SmsMessage[];
  /** Where the next page starts in the inbox, or null when there is nothing older. */
  nextOffset: number | null;
};

const BATCH_SIZE = 300;
const MIN_RESULTS = 25;

/** Reads the inbox in batches until it has a screenful of transactions or reaches the end. */
export async function loadTransactionPage(
  getMessages: (options: GetMessagesOptions) => Promise<SmsMessage[]>,
  startOffset: number,
): Promise<TransactionPage> {
  const messages: SmsMessage[] = [];
  let offset = startOffset;

  while (messages.length < MIN_RESULTS) {
    const batch = await getMessages({ sinceMs: 0, limit: BATCH_SIZE, offset });
    messages.push(...batch.filter((sms) => isLikelyTransactionSms(sms.sender, sms.body)));
    if (batch.length < BATCH_SIZE) return { messages, nextOffset: null };
    offset += batch.length;
  }
  return { messages, nextOffset: offset };
}

/** Adds an older page. New arrivals shift offsets, so the same message can be read twice. */
export function appendPage(current: SmsMessage[], older: SmsMessage[]): SmsMessage[] {
  const seen = new Set(current.map((sms) => sms.id));
  return [...current, ...older.filter((sms) => !seen.has(sms.id))];
}
