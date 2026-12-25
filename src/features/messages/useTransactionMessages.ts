import { addSmsReceivedListener, getMessages, type SmsMessage } from '@modules/sms-reader';
import { useCallback, useEffect, useRef, useState } from 'react';
import { AppState } from 'react-native';

import { isLikelyTransactionSms } from '@/parsing/isLikelyTransactionSms';

import { appendPage, loadTransactionPage } from './loadTransactionPage';

type Status = 'loading' | 'ready' | 'error';

/** Likely transaction messages, newest first. Kept in memory only. */
export function useTransactionMessages() {
  const [messages, setMessages] = useState<SmsMessage[]>([]);
  const [status, setStatus] = useState<Status>('loading');
  const [refreshing, setRefreshing] = useState(false);

  const nextOffset = useRef<number | null>(null);
  const loadingMore = useRef(false);
  // Goes up on every reload, so results from an older request can be ignored.
  const generation = useRef(0);
  const liveCount = useRef(0);

  const reload = useCallback((): Promise<void> => {
    const current = ++generation.current;
    return loadTransactionPage(getMessages, 0).then(
      (page) => {
        if (current !== generation.current) return;
        nextOffset.current = page.nextOffset;
        setMessages(page.messages);
        setStatus('ready');
      },
      () => {
        if (current === generation.current) setStatus('error');
      },
    );
  }, []);

  const loadMore = useCallback(async () => {
    const offset = nextOffset.current;
    if (offset === null || loadingMore.current) return;
    loadingMore.current = true;
    const current = generation.current;
    try {
      const page = await loadTransactionPage(getMessages, offset);
      if (current !== generation.current) return;
      nextOffset.current = page.nextOffset;
      setMessages((existing) => appendPage(existing, page.messages));
    } catch {
      if (current === generation.current) setStatus('error');
    } finally {
      loadingMore.current = false;
    }
  }, []);

  const refresh = useCallback(async () => {
    setRefreshing(true);
    await reload();
    setRefreshing(false);
  }, [reload]);

  const retry = useCallback(() => {
    setStatus('loading');
    void reload();
  }, [reload]);

  useEffect(() => {
    void reload();
    const appState = AppState.addEventListener('change', (state) => {
      if (state === 'active') void reload();
    });
    const incoming = addSmsReceivedListener((sms) => {
      if (!isLikelyTransactionSms(sms.sender, sms.body)) return;
      // The inbox copy, with its real id, replaces this one on the next reload.
      const id = `live-${++liveCount.current}`;
      setMessages((existing) => [{ ...sms, id }, ...existing]);
    });
    return () => {
      appState.remove();
      incoming.remove();
    };
  }, [reload]);

  return { messages, status, refreshing, refresh, retry, loadMore };
}
