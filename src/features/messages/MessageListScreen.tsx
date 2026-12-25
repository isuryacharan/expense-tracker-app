import type { SmsMessage } from '@modules/sms-reader';
import { ActivityIndicator, FlatList, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button } from '@/components/Button';
import { colors } from '@/theme';

import { useTransactionMessages } from './useTransactionMessages';

export function MessageListScreen() {
  const insets = useSafeAreaInsets();
  const { messages, status, refreshing, refresh, retry, loadMore } = useTransactionMessages();

  return (
    <View style={[styles.screen, { paddingTop: insets.top }]}>
      <Text accessibilityRole="header" style={styles.title}>
        Transaction messages
      </Text>
      {status === 'loading' ? (
        <View style={styles.centered}>
          <ActivityIndicator
            size="large"
            color={colors.primary}
            accessibilityLabel="Loading messages"
          />
        </View>
      ) : status === 'error' ? (
        <View style={styles.centered}>
          <Text style={styles.stateTitle}>Couldn’t read your messages</Text>
          <Text style={styles.stateText}>
            Check that SMS access is still allowed, then try again.
          </Text>
          <Button label="Try again" onPress={retry} />
        </View>
      ) : (
        <FlatList
          data={messages}
          keyExtractor={(sms) => sms.id}
          renderItem={({ item }) => <MessageRow sms={item} />}
          onEndReached={loadMore}
          refreshing={refreshing}
          onRefresh={refresh}
          contentContainerStyle={[styles.list, { paddingBottom: insets.bottom + 16 }]}
          ListEmptyComponent={
            <View style={styles.centered}>
              <Text style={styles.stateTitle}>No transaction messages yet</Text>
              <Text style={styles.stateText}>
                Alerts from your bank, cards, wallets, UPI and FASTag will appear here. Pull down to
                check again.
              </Text>
            </View>
          }
        />
      )}
    </View>
  );
}

function MessageRow({ sms }: { sms: SmsMessage }) {
  return (
    <View style={styles.row}>
      <View style={styles.rowHeader}>
        <Text style={styles.sender} numberOfLines={1}>
          {sms.sender}
        </Text>
        <Text style={styles.time}>{formatTime(sms.timestampMs)}</Text>
      </View>
      <Text style={styles.body}>{sms.body}</Text>
    </View>
  );
}

function formatTime(timestampMs: number): string {
  return new Date(timestampMs).toLocaleString('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
  });
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.background },
  title: {
    fontSize: 24,
    fontWeight: '700',
    color: colors.text,
    paddingHorizontal: 16,
    paddingVertical: 16,
  },
  list: { flexGrow: 1, paddingHorizontal: 16, gap: 10 },
  centered: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24, gap: 12 },
  stateTitle: { fontSize: 18, fontWeight: '600', color: colors.text, textAlign: 'center' },
  stateText: { fontSize: 15, lineHeight: 22, color: colors.mutedText, textAlign: 'center' },
  row: {
    backgroundColor: colors.surface,
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: 10,
    padding: 14,
    gap: 6,
  },
  rowHeader: { flexDirection: 'row', justifyContent: 'space-between', gap: 12 },
  sender: { flexShrink: 1, fontSize: 14, fontWeight: '600', color: colors.text },
  time: { fontSize: 13, color: colors.mutedText },
  body: { fontSize: 15, lineHeight: 21, color: colors.text },
});
