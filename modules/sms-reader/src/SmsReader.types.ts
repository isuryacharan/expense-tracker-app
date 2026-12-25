export type SmsMessage = {
  /** Row id in the phone's SMS inbox. */
  id: string;
  sender: string;
  body: string;
  /** When the phone received the message, in Unix milliseconds. */
  timestampMs: number;
};

/** A message that just arrived. It has no id because the inbox may not have saved it yet. */
export type IncomingSms = Omit<SmsMessage, 'id'>;

export type GetMessagesOptions = {
  /** Only return messages received at or after this time. */
  sinceMs: number;
  /** 1 to 1000. */
  limit: number;
  offset: number;
};

export type SmsReaderEvents = {
  onSmsReceived: (message: IncomingSms) => void;
};
