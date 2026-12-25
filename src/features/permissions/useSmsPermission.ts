import { useCallback, useEffect, useState } from 'react';
import { AppState } from 'react-native';

import { hasSmsPermission, requestSmsPermission, type SmsPermission } from './smsPermission';

export type SmsPermissionState = 'checking' | 'notAsked' | SmsPermission;

export function useSmsPermission() {
  const [state, setState] = useState<SmsPermissionState>('checking');

  useEffect(() => {
    let active = true;
    const check = async () => {
      const granted = await hasSmsPermission().catch(() => false);
      if (!active) return;
      setState((current) => {
        if (granted) return 'granted';
        // Android cannot tell us why a permission is missing, so keep what the last request said.
        return current === 'checking' || current === 'granted' ? 'notAsked' : current;
      });
    };

    void check();
    // Picks up a change made in Android settings.
    const subscription = AppState.addEventListener('change', (appState) => {
      if (appState === 'active') void check();
    });
    return () => {
      active = false;
      subscription.remove();
    };
  }, []);

  const request = useCallback(async () => {
    setState(await requestSmsPermission().catch(() => 'denied' as const));
  }, []);

  return { state, request };
}
