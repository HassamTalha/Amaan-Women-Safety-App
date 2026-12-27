# amaan_sms

A small Android plugin used by Amaan. It sends a text message with Android's own `SmsManager` and only
reports success once the phone says every part of the message has left it.

It uses the application context, so it also works from a background service where no screen is open.
That is why Amaan does not depend on one of the older SMS packages, which are no longer maintained.

The app must hold the `SEND_SMS` permission before calling `AmaanSms.send`.
