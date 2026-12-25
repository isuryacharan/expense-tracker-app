import { PermissionsAndroid, type PermissionStatus } from 'react-native';

/**
 * - `denied`: Android will show its dialog again if we ask.
 * - `blocked`: Android no longer shows the dialog, so the user has to use app settings.
 */
export type SmsPermission = 'granted' | 'denied' | 'blocked';

const { READ_SMS, RECEIVE_SMS } = PermissionsAndroid.PERMISSIONS;

export async function hasSmsPermission(): Promise<boolean> {
  const [read, receive] = await Promise.all([
    PermissionsAndroid.check(READ_SMS),
    PermissionsAndroid.check(RECEIVE_SMS),
  ]);
  return read && receive;
}

export async function requestSmsPermission(): Promise<SmsPermission> {
  const results = await PermissionsAndroid.requestMultiple([READ_SMS, RECEIVE_SMS]);
  return combineResults([results[READ_SMS], results[RECEIVE_SMS]]);
}

export function combineResults(results: (PermissionStatus | undefined)[]): SmsPermission {
  if (results.every((result) => result === 'granted')) return 'granted';
  return results.includes('never_ask_again') ? 'blocked' : 'denied';
}
