package expo.modules.smsreader

import android.content.Context
import expo.modules.kotlin.exception.CodedException
import expo.modules.kotlin.exception.Exceptions
import expo.modules.kotlin.functions.Coroutine
import expo.modules.kotlin.modules.Module
import expo.modules.kotlin.modules.ModuleDefinition
import expo.modules.kotlin.records.Field
import expo.modules.kotlin.records.Record
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

private const val SMS_RECEIVED_EVENT = "onSmsReceived"

class GetMessagesOptions : Record {
  @Field
  val sinceMs: Long = 0

  @Field
  val limit: Int = 200

  @Field
  val offset: Int = 0
}

class InvalidOptionsException :
  CodedException("limit must be between 1 and 1000, and offset must not be negative")

class SmsPermissionException :
  CodedException("READ_SMS permission is not granted")

class SmsReaderModule : Module() {
  private var receiver: SmsReceiver? = null

  private val context: Context
    get() = appContext.reactContext ?: throw Exceptions.ReactContextLost()

  override fun definition() = ModuleDefinition {
    Name("SmsReader")

    Events(SMS_RECEIVED_EVENT)

    AsyncFunction("getMessages") Coroutine { options: GetMessagesOptions ->
      if (options.limit !in 1..1000 || options.offset < 0) {
        throw InvalidOptionsException()
      }
      val resolver = context.contentResolver
      return@Coroutine withContext(Dispatchers.IO) {
        try {
          readInbox(resolver, options.sinceMs, options.limit, options.offset)
        } catch (_: SecurityException) {
          throw SmsPermissionException()
        }
      }
    }

    OnStartObserving(SMS_RECEIVED_EVENT) {
      if (receiver == null) {
        receiver = SmsReceiver { message -> sendEvent(SMS_RECEIVED_EVENT, message) }
          .also { it.register(context.applicationContext) }
      }
    }

    OnStopObserving(SMS_RECEIVED_EVENT) {
      stopReceiver()
    }

    OnDestroy {
      stopReceiver()
    }
  }

  private fun stopReceiver() {
    receiver?.unregister()
    receiver = null
  }
}
