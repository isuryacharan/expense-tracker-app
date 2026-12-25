import { NativeModule, requireNativeModule } from 'expo';

import type {
  GetMessagesOptions,
  IncomingSms,
  SmsMessage,
  SmsReaderEvents,
} from './SmsReader.types';

declare class SmsReaderModule extends NativeModule<SmsReaderEvents> {
  getMessages(options: GetMessagesOptions): Promise<SmsMessage[]>;
}

const SmsReader = requireNativeModule<SmsReaderModule>('SmsReader');

/** Reads inbox messages, newest first. Rejects if READ_SMS is not granted. */
export function getMessages(options: GetMessagesOptions): Promise<SmsMessage[]> {
  return SmsReader.getMessages(options);
}

/** Listens for new SMS while the app is running. Needs RECEIVE_SMS. */
export function addSmsReceivedListener(listener: (message: IncomingSms) => void): {
  remove: () => void;
} {
  return SmsReader.addListener('onSmsReceived', listener);
}
