import { MessageListScreen } from '@/features/messages/MessageListScreen';
import { PermissionScreen } from '@/features/permissions/PermissionScreen';
import { useSmsPermission } from '@/features/permissions/useSmsPermission';

export default function Index() {
  const { state, request } = useSmsPermission();

  if (state === 'checking') return null;
  if (state === 'granted') return <MessageListScreen />;
  return <PermissionScreen state={state} onRequest={request} />;
}
