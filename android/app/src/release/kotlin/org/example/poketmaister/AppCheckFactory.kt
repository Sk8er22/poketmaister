package org.example.poketmaister

import com.google.firebase.appcheck.AppCheckProviderFactory
import com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory

internal fun appCheckFactory(debug: Boolean): AppCheckProviderFactory =
    PlayIntegrityAppCheckProviderFactory.getInstance()
