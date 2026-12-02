package com.markcs.workcontactssync.contacts

import android.accounts.AbstractAccountAuthenticator
import android.accounts.Account
import android.accounts.AccountAuthenticatorResponse
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.IBinder

/**
 * Minimal stub authenticator for our local account type.
 *
 * WHY: the system ContactsProvider purges raw contacts (and groups) whose
 * account type is not backed by a registered AccountManager account. Without
 * this, every synced contact is silently deleted the next time the provider
 * refreshes its account list. ContactWriter.ensureAccount() creates the
 * actual account; this service just makes the account type valid.
 * Users cannot add the account manually and no credentials exist.
 */
class AuthenticatorService : Service() {
    private lateinit var authenticator: StubAuthenticator

    override fun onCreate() {
        super.onCreate()
        authenticator = StubAuthenticator(this)
    }

    override fun onBind(intent: Intent?): IBinder? = authenticator.iBinder

    private class StubAuthenticator(context: Context) : AbstractAccountAuthenticator(context) {
        override fun editProperties(r: AccountAuthenticatorResponse?, t: String?): Bundle? = null
        override fun addAccount(
            r: AccountAuthenticatorResponse?, t: String?, a: String?,
            f: Array<out String>?, o: Bundle?
        ): Bundle? = null
        override fun confirmCredentials(r: AccountAuthenticatorResponse?, a: Account?, o: Bundle?): Bundle? = null
        override fun getAuthToken(
            r: AccountAuthenticatorResponse?, a: Account?, t: String?, o: Bundle?
        ): Bundle? = null
        override fun getAuthTokenLabel(t: String?): String? = null
        override fun updateCredentials(
            r: AccountAuthenticatorResponse?, a: Account?, t: String?, o: Bundle?
        ): Bundle? = null
        override fun hasFeatures(r: AccountAuthenticatorResponse?, a: Account?, f: Array<out String>?): Bundle? =
            Bundle().apply { putBoolean(android.accounts.AccountManager.KEY_BOOLEAN_RESULT, false) }
    }
}
