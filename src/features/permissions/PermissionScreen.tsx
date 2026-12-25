import { Linking, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button } from '@/components/Button';
import { colors } from '@/theme';

type Props = {
  state: 'notAsked' | 'denied' | 'blocked';
  onRequest: () => void;
};

const REASONS = [
  'Your bank, card, wallet, UPI and FASTag alerts arrive by SMS. The app reads them to find your spending.',
  'Everything stays on this phone. Your messages are never uploaded.',
  'OTPs and personal messages are ignored. The app cannot send SMS.',
];

export function PermissionScreen({ state, onRequest }: Props) {
  const insets = useSafeAreaInsets();
  const openSettings = () => void Linking.openSettings();

  return (
    <ScrollView
      contentContainerStyle={[
        styles.content,
        { paddingTop: insets.top + 48, paddingBottom: insets.bottom + 24 },
      ]}>
      <Text accessibilityRole="header" style={styles.title}>
        Allow SMS access
      </Text>
      {REASONS.map((reason) => (
        <Text key={reason} style={styles.reason}>
          {reason}
        </Text>
      ))}

      {state === 'denied' && (
        <Text style={styles.notice}>
          SMS access was denied. The app can’t show any transactions without it.
        </Text>
      )}
      {state === 'blocked' && (
        <Text style={styles.notice}>
          Android has blocked the permission request. Open app settings, then choose Permissions,
          SMS, Allow. If SMS can’t be changed, look for “Allow restricted settings” in the ⋮ menu of
          the app settings page.
        </Text>
      )}

      <View style={styles.actions}>
        {state === 'blocked' ? (
          <>
            <Button label="Open app settings" onPress={openSettings} />
            <Button label="Ask again" onPress={onRequest} variant="secondary" />
          </>
        ) : (
          <Button label={state === 'denied' ? 'Try again' : 'Allow SMS access'} onPress={onRequest} />
        )}
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  content: { flexGrow: 1, paddingHorizontal: 24, gap: 16 },
  title: { fontSize: 28, fontWeight: '700', color: colors.text },
  reason: { fontSize: 16, lineHeight: 24, color: colors.mutedText },
  notice: {
    fontSize: 15,
    lineHeight: 22,
    color: colors.text,
    backgroundColor: colors.surface,
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: 10,
    padding: 16,
  },
  actions: { marginTop: 8, gap: 8 },
});
